import 'package:first_project/core/utils/stream_utils.dart';

/// Exposes the current local reward point total for display.
class UserPointsService {
  UserPointsService._();

  static final UserPointsService instance = UserPointsService._();

  /// Points granted to the sender for each check-in question they send.
  static const int pointsPerQuestion = 10;

  Stream<int>? _cachedStream;

  /// Live stream of the signed-in user's point total.
  Stream<int> watchPoints() {
    _cachedStream ??= broadcastValueStream(0);
    return _cachedStream!;
  }
}
