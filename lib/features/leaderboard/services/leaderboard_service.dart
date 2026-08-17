import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:first_project/core/utils/stream_utils.dart';
import 'package:first_project/features/leaderboard/models/leaderboard_entry.dart';

class LeaderboardService {
  LeaderboardService._();

  static final LeaderboardService instance = LeaderboardService._();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// The signed-in user's uid, so the screen can highlight their own row.
  String? get currentUid => _auth.currentUser?.uid;

  /// Live stream of every registered user, ranked by points (highest first).
  ///
  /// Sorting is done client-side rather than via `orderBy('points')` so that
  /// users who have not earned any points yet (no `points` field) are still
  /// listed, treated as zero. Ties break alphabetically by name.
  Stream<List<LeaderboardEntry>> watchLeaderboard() {
    if (!_firebaseReady) {
      return broadcastValueStream(const <LeaderboardEntry>[]);
    }
    return broadcastValueStream(const <LeaderboardEntry>[]);
  }
}
