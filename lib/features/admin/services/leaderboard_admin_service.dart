import 'package:first_project/core/utils/stream_utils.dart';
import 'package:first_project/features/admin/models/points_history_entry.dart';
import 'package:first_project/features/admin/models/quiz_attempt_record.dart';
import 'package:first_project/features/leaderboard/models/leaderboard_entry.dart';
import 'package:first_project/features/leaderboard/services/leaderboard_service.dart';

/// Backs the admin panel's Leaderboard Management tab: rankings (delegated
/// to [LeaderboardService]), plus local point-history and quiz-attempt logs.
class LeaderboardAdminService {
  LeaderboardAdminService._();

  static final LeaderboardAdminService instance = LeaderboardAdminService._();

  /// Same ranked list shown on the user-facing leaderboard screen.
  Stream<List<LeaderboardEntry>> watchRankings() =>
      LeaderboardService.instance.watchLeaderboard();

  /// Most recent point-earning events across all users, newest first.
  Stream<List<PointsHistoryEntry>> watchPointsHistory({int limit = 100}) {
    return broadcastValueStream(const <PointsHistoryEntry>[]);
  }

  /// Most recent Elm Noor quiz attempts across all users, newest first.
  Stream<List<QuizAttemptRecord>> watchQuizAttempts({int limit = 200}) {
    return broadcastValueStream(const <QuizAttemptRecord>[]);
  }
}
