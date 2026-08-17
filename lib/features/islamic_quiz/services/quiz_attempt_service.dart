import 'package:first_project/features/islamic_quiz/models/quiz_question.dart';

/// Keeps the quiz flow API intact after remote attempt logging was removed.
class QuizAttemptService {
  QuizAttemptService._();

  static final QuizAttemptService instance = QuizAttemptService._();

  Future<void> recordAttempt({
    required QuizTopic topic,
    required int correct,
    required int total,
    required int sessionPoints,
  }) async {}
}
