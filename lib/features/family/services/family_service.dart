import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:first_project/core/utils/stream_utils.dart';
import 'package:first_project/features/family/models/family_member.dart';
import 'package:first_project/features/family/models/family_relation.dart';
import 'package:first_project/features/family/models/family_request.dart';

/// Outcome of attempting to send a family request, so the UI can show the
/// right message without re-checking Firestore itself.
enum SendRequestResult {
  sent,
  selfRequest,
  alreadyRequested,
  alreadyFamily,
  notSignedIn,
  error,
}

/// Local family-request facade. Remote persistence has been removed, so the UI
/// receives empty streams unless data is added locally during this process.
class FamilyService {
  FamilyService._();

  static final FamilyService instance = FamilyService._();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  final List<FamilyRequest> _requests = <FamilyRequest>[];

  String? get currentUid {
    if (!_firebaseReady) return null;
    return _auth.currentUser?.uid;
  }

  /// Deterministic request id for a directed pair (requester -> recipient).
  String _pairId(String from, String to) => '${from}_$to';

  /// Sends a pending family request to [toUid]. Returns a [SendRequestResult]
  /// describing what happened; no `family_members` write occurs here.
  Future<SendRequestResult> sendRequest({
    required String toUid,
    required String toName,
    required FamilyRelation relation,
    String? toPhoto,
    String? toEmail,
  }) async {
    final me = currentUid;
    if (!_firebaseReady || me == null) return SendRequestResult.notSignedIn;
    if (me == toUid) return SendRequestResult.selfRequest;

    try {
      // A request in either direction settles the relationship: if one was
      // accepted the two are already family (so no reverse request), and if one
      // is still pending a request is already outstanding between them. This is
      // what stops user B from re-adding user A after A added B.
      final pairIds = {_pairId(me, toUid), _pairId(toUid, me)};
      final statuses = _requests
          .where((request) => pairIds.contains(request.id))
          .map((request) => request.status);
      if (statuses.contains(FamilyRequestStatus.accepted)) {
        return SendRequestResult.alreadyFamily;
      }
      if (statuses.contains(FamilyRequestStatus.pending)) {
        return SendRequestResult.alreadyRequested;
      }

      final user = _auth.currentUser;
      final myEmail = user?.email ?? '';
      final myName = user?.displayName ?? myEmail.split('@').first;
      _requests.add(
        FamilyRequest.fromMap(_pairId(me, toUid), {
          'from_uid': me,
          'from_name': myName,
          'from_photo': user?.photoURL ?? '',
          'from_email': myEmail,
          'to_uid': toUid,
          'to_name': toName,
          'to_photo': toPhoto ?? '',
          'to_email': toEmail ?? '',
          'relationship': relation.key,
          'status': 'pending',
          'created_at': DateTime.now(),
        }),
      );
      return SendRequestResult.sent;
    } catch (_) {
      return SendRequestResult.error;
    }
  }

  /// Pending requests addressed to the signed-in user, newest first.
  ///
  /// Filtered to `pending` and sorted in memory so the query needs only the
  /// single-field auto index on `to_uid` (no composite index to deploy).
  Stream<List<FamilyRequest>> watchIncomingRequests() {
    final me = currentUid;
    if (!_firebaseReady || me == null) {
      return broadcastValueStream(const <FamilyRequest>[]);
    }
    final list =
        _requests
            .where(
              (request) =>
                  request.toUid == me &&
                  request.status == FamilyRequestStatus.pending,
            )
            .toList()
          ..sort(_newestFirst);
    return broadcastValueStream(list);
  }

  /// Live count of pending incoming requests, for the badge.
  Stream<int> watchIncomingCount() =>
      watchIncomingRequests().map((list) => list.length);

  /// Requests the signed-in user has *sent*, newest first, in every status.
  ///
  /// Lets the profile show each outgoing request with its current status
  /// (pending / accepted / declined). Sorted in memory so the query needs only
  /// the single-field auto index on `from_uid`.
  Stream<List<FamilyRequest>> watchOutgoingRequests() {
    final me = currentUid;
    if (!_firebaseReady || me == null) {
      return broadcastValueStream(const <FamilyRequest>[]);
    }
    final list = _requests.where((request) => request.fromUid == me).toList()
      ..sort(_newestFirst);
    return broadcastValueStream(list);
  }

  /// Forces a server round-trip for both request streams, for pull-to-refresh.
  /// The active snapshot listeners pick up anything new; awaiting the gets keeps
  /// the refresh indicator visible until the fetch actually completes.
  Future<void> refreshFamilyData() async {
    return;
  }

  /// Recipient accepts a request. Flipping the status to `accepted` is all
  /// that's needed: the requester's family list is derived from their accepted
  /// requests (see [watchFamilyMembers]).
  Future<void> accept(FamilyRequest request) async {
    if (!_firebaseReady) return;
    _replaceStatus(request, FamilyRequestStatus.accepted);
  }

  /// Recipient declines a request. A declined request is never counted as a
  /// family member.
  Future<void> decline(FamilyRequest request) async {
    if (!_firebaseReady) return;
    _replaceStatus(request, FamilyRequestStatus.declined);
  }

  /// The signed-in user's accepted family members, shown on their profile.
  ///
  /// Combines both directions of an accepted request, so the relationship is
  /// reflected on *both* profiles:
  ///  * requests this user sent (`from_uid == me`) — the other person appears
  ///    with the relation this user chose (e.g. "Father");
  ///  * requests this user received (`to_uid == me`) — the requester appears
  ///    with the inverted relation (whoever called us their father appears as
  ///    our "Child").
  /// A name can still never appear without acceptance because only accepted
  /// local requests are converted into members.
  Stream<List<FamilyMember>> watchFamilyMembers() {
    final me = currentUid;
    if (!_firebaseReady || me == null) {
      return broadcastValueStream(const <FamilyMember>[]);
    }

    final sent = _acceptedMembers(
      _requests.where((request) => request.fromUid == me),
      asRecipient: false,
    );
    final received = _acceptedMembers(
      _requests.where((request) => request.toUid == me),
      asRecipient: true,
    );
    return broadcastValueStream(<FamilyMember>[...sent, ...received]);
  }

  /// Maps a request snapshot to accepted [FamilyMember]s. When [asRecipient] is
  /// true the snapshot holds requests addressed to us, so the member is the
  /// *sender* and the relationship is inverted; otherwise it is the recipient
  /// of requests we sent.
  List<FamilyMember> _acceptedMembers(
    Iterable<FamilyRequest> requests, {
    required bool asRecipient,
  }) {
    return requests
        .where((r) => r.status == FamilyRequestStatus.accepted)
        .map(
          (r) => asRecipient
              ? FamilyMember(
                  uid: r.fromUid,
                  name: r.resolvedFromName,
                  photoUrl: r.fromPhoto,
                  email: r.fromEmail,
                  since: r.createdAt,
                  relation: r.relation,
                  inverse: true,
                )
              : FamilyMember(
                  uid: r.toUid,
                  name: r.toName,
                  photoUrl: r.toPhoto,
                  email: r.toEmail,
                  since: r.createdAt,
                  relation: r.relation,
                ),
        )
        .where((m) => m.uid.isNotEmpty)
        .toList();
  }

  int _newestFirst(FamilyRequest a, FamilyRequest b) {
    final at = a.createdAt;
    final bt = b.createdAt;
    if (at == null && bt == null) return 0;
    if (at == null) return 1;
    if (bt == null) return -1;
    return bt.compareTo(at);
  }

  void _replaceStatus(FamilyRequest request, FamilyRequestStatus status) {
    final index = _requests.indexWhere((item) => item.id == request.id);
    if (index == -1) return;
    _requests[index] = FamilyRequest(
      id: request.id,
      fromUid: request.fromUid,
      fromName: request.fromName,
      fromPhoto: request.fromPhoto,
      fromEmail: request.fromEmail,
      toUid: request.toUid,
      toName: request.toName,
      toPhoto: request.toPhoto,
      toEmail: request.toEmail,
      status: status,
      createdAt: request.createdAt,
      relation: request.relation,
    );
  }
}
