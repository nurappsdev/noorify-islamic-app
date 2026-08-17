/// One finished Elm Noor quiz attempt row for the admin panel.
class QuizAttemptRecord {
  const QuizAttemptRecord({
    required this.uid,
    required this.topic,
    required this.correct,
    required this.total,
    required this.sessionPoints,
    required this.createdAt,
  });

  final String uid;
  final String topic;
  final int correct;
  final int total;
  final int sessionPoints;
  final DateTime? createdAt;

  double get accuracy => total <= 0 ? 0 : correct / total;

  factory QuizAttemptRecord.fromMap(String uid, Map<String, dynamic> data) {
    final rawCorrect = data['correct'];
    final rawTotal = data['total'];
    final rawPoints = data['session_points'];
    final rawCreatedAt = data['created_at'];
    return QuizAttemptRecord(
      uid: uid,
      topic: (data['topic'] ?? '').toString(),
      correct: rawCorrect is num ? rawCorrect.toInt() : 0,
      total: rawTotal is num ? rawTotal.toInt() : 0,
      sessionPoints: rawPoints is num ? rawPoints.toInt() : 0,
      createdAt: rawCreatedAt is DateTime
          ? rawCreatedAt
          : rawCreatedAt is String
          ? DateTime.tryParse(rawCreatedAt)
          : null,
    );
  }
}
