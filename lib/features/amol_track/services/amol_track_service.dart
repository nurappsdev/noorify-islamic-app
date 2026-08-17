import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:first_project/features/amol_track/models/amol_track_models.dart';

/// Persists which deeds the user has marked done, keyed by calendar date.
///
/// A local JSON mirror (via [DefaultCacheManager]) keeps the tracker working
/// with no network or account.
///
/// This is a process-wide singleton: the tracker screen and the home card share
/// one in-memory store, so a toggle on either is reflected on the other in real
/// time via [revision].
class AmolTrackService {
  AmolTrackService._();

  static final AmolTrackService _instance = AmolTrackService._();

  factory AmolTrackService() => _instance;

  static const _cacheKey = 'amol_track_v1';

  final BaseCacheManager _cache = DefaultCacheManager();

  /// `dateKey -> set of completed item ids`.
  final Map<String, Set<String>> _byDate = {};
  bool _loaded = false;

  /// Bumped on every change so listeners (e.g. the home card) can rebuild.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  bool get _firebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  String? get _uid => _firebaseReady ? _auth.currentUser?.uid : null;

  StreamSubscription<User?>? _authSub;
  String? _boundUid;

  /// Normalises a [DateTime] to a stable `yyyy-MM-dd` storage key. The format is
  /// chosen so that document ids sort chronologically (used for trends).
  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Loads the local mirror for an instant first paint. Safe to call repeatedly.
  Future<void> load() async {
    if (!_loaded) {
      await _loadLocal();
      _loaded = true;
    }
    _bindAuth();
    await _syncAuthScope();
  }

  Future<void> _loadLocal() async {
    try {
      final cached = await _cache.getFileFromCache(_cacheKey);
      if (cached != null && await cached.file.exists()) {
        final raw = await cached.file.readAsString();
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          decoded.forEach((key, value) {
            if (value is List) {
              _byDate[key.toString()] = value.map((e) => e.toString()).toSet();
            }
          });
        }
      }
    } catch (_) {
      // Ignore corrupted local data and start fresh.
    }
  }

  /// Re-binds local data whenever the signed-in user changes.
  void _bindAuth() {
    if (!_firebaseReady || _authSub != null) return;
    _authSub = _auth.authStateChanges().listen((_) {
      unawaited(_syncAuthScope());
    });
  }

  /// Clears account-scoped local data when signing out or switching accounts.
  Future<void> _syncAuthScope() async {
    final uid = _uid;

    if (uid == null) {
      if (_boundUid != null) {
        _boundUid = null;
        _byDate.clear();
        await _clearLocal();
        revision.value++;
      }
      return;
    }

    if (_boundUid == uid) return;
    if (_boundUid != null) {
      _byDate.clear();
      await _clearLocal();
      revision.value++;
    }
    _boundUid = uid;
  }

  /// The set of completed item ids for [date] (empty if none recorded).
  Set<String> completedFor(DateTime date) =>
      Set<String>.from(_byDate[dateKey(date)] ?? const <String>{});

  /// Count of completed deeds for [date].
  int completedCountFor(DateTime date) => _byDate[dateKey(date)]?.length ?? 0;

  /// Weighted score for [date] — the sum of the weights of every deed marked
  /// done that day (0..[kAmolMaxScore]).
  int scoreFor(DateTime date) =>
      amolScoreForIds(_byDate[dateKey(date)] ?? const <String>{});

  /// Flips the done state of [itemId] on [date] and persists the change to the
  /// local mirror.
  Future<bool> toggle(DateTime date, String itemId) async {
    final key = dateKey(date);
    final set = _byDate.putIfAbsent(key, () => <String>{});
    final nowDone = !set.remove(itemId);
    if (nowDone) set.add(itemId);
    final cleared = set.isEmpty;
    if (cleared) _byDate.remove(key);
    revision.value++;
    await _persist();
    return nowDone;
  }

  Future<void> _persist() async {
    final payload = <String, dynamic>{
      for (final entry in _byDate.entries) entry.key: entry.value.toList(),
    };
    await _cache.putFile(
      _cacheKey,
      Uint8List.fromList(utf8.encode(jsonEncode(payload))),
      key: _cacheKey,
      fileExtension: 'json',
    );
  }

  Future<void> _clearLocal() async {
    try {
      await _cache.removeFile(_cacheKey);
    } catch (_) {
      // Nothing cached yet — fine.
    }
  }
}
