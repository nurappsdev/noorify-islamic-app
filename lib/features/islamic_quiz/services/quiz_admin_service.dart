import 'package:first_project/core/utils/stream_utils.dart';
import 'package:first_project/features/islamic_quiz/models/quiz_question.dart';

/// A custom quiz question created in the admin panel for the current runtime.
class RemoteQuizQuestion {
  const RemoteQuizQuestion({
    required this.id,
    required this.topic,
    required this.questionEn,
    required this.questionBn,
    required this.optionsEn,
    required this.optionsBn,
    required this.correctIndex,
    required this.active,
  });

  final String id;
  final QuizTopic topic;
  final String questionEn;
  final String questionBn;
  final List<String> optionsEn;
  final List<String> optionsBn;
  final int correctIndex;
  final bool active;

  factory RemoteQuizQuestion.fromMap(String id, Map<String, dynamic> data) {
    final topic = QuizAdminService.topicFromKey(
      (data['topic'] ?? '').toString(),
    );
    if (topic == null) {
      return RemoteQuizQuestion(
        id: id,
        topic: QuizTopic.quran,
        questionEn: '',
        questionBn: '',
        optionsEn: const [],
        optionsBn: const [],
        correctIndex: 0,
        active: false,
      );
    }

    List<String> readOptions(String key) {
      final raw = data[key];
      if (raw is! Iterable) return const [];
      return raw.map((value) => value.toString()).toList();
    }

    final correctIndex = data['correct_index'];
    return RemoteQuizQuestion(
      id: id,
      topic: topic,
      questionEn: (data['question_en'] ?? '').toString(),
      questionBn: (data['question_bn'] ?? '').toString(),
      optionsEn: readOptions('options_en'),
      optionsBn: readOptions('options_bn'),
      correctIndex: correctIndex is num ? correctIndex.toInt() : 0,
      active: data['active'] != false,
    );
  }

  /// Converts to the in-quiz model, falling back to the other language when
  /// one side was left empty in the editor.
  QuizQuestion toQuizQuestion() {
    final en = optionsEn.isNotEmpty ? optionsEn : optionsBn;
    final bn = optionsBn.isNotEmpty ? optionsBn : optionsEn;
    return QuizQuestion(
      questionEn: questionEn.isNotEmpty ? questionEn : questionBn,
      questionBn: questionBn.isNotEmpty ? questionBn : questionEn,
      optionsEn: en,
      optionsBn: bn,
      correctIndex: correctIndex,
    );
  }

  bool get isPlayable {
    final options = optionsEn.isNotEmpty ? optionsEn : optionsBn;
    return (questionEn.isNotEmpty || questionBn.isNotEmpty) &&
        options.length >= 2 &&
        correctIndex >= 0 &&
        correctIndex < options.length;
  }
}

class QuizAdminService {
  QuizAdminService._();

  static final QuizAdminService instance = QuizAdminService._();

  final List<RemoteQuizQuestion> _questions = <RemoteQuizQuestion>[];

  static String topicKey(QuizTopic topic) {
    switch (topic) {
      case QuizTopic.quran:
        return 'quran';
      case QuizTopic.hadith:
        return 'hadith';
      case QuizTopic.elmNoor:
        return 'elm_noor';
      case QuizTopic.fiqh:
        return 'fiqh';
    }
  }

  static QuizTopic? topicFromKey(String key) {
    switch (key) {
      case 'quran':
        return QuizTopic.quran;
      case 'hadith':
        return QuizTopic.hadith;
      case 'elm_noor':
        return QuizTopic.elmNoor;
      case 'fiqh':
        return QuizTopic.fiqh;
    }
    return null;
  }

  /// Every stored question, newest first — for the admin panel list.
  Stream<List<RemoteQuizQuestion>> watchAllQuestions() {
    return broadcastValueStream(List<RemoteQuizQuestion>.from(_questions));
  }

  /// Active, playable questions for one topic — merged into the bundled bank
  /// when the user starts a quiz. `active` is filtered client-side so the
  /// query needs no composite index.
  Future<List<QuizQuestion>> fetchActiveQuestions(QuizTopic topic) async {
    return _questions
        .where((question) => question.topic == topic)
        .where((question) => question.active && question.isPlayable)
        .map((question) => question.toQuizQuestion())
        .toList();
  }

  Future<String> upsertQuestion({
    String? id,
    required QuizTopic topic,
    required String questionEn,
    required String questionBn,
    required List<String> optionsEn,
    required List<String> optionsBn,
    required int correctIndex,
    required bool active,
  }) async {
    final payload = <String, dynamic>{
      'topic': topicKey(topic),
      'question_en': questionEn.trim(),
      'question_bn': questionBn.trim(),
      'options_en': optionsEn.map((option) => option.trim()).toList(),
      'options_bn': optionsBn.map((option) => option.trim()).toList(),
      'correct_index': correctIndex,
      'active': active,
      'updated_at': DateTime.now().toUtc(),
    };

    final questionId = id ?? 'local_${DateTime.now().microsecondsSinceEpoch}';
    final question = RemoteQuizQuestion.fromMap(questionId, payload);
    _questions.removeWhere((item) => item.id == questionId);
    _questions.insert(0, question);
    return questionId;
  }

  Future<void> setActive(String id, bool active) async {
    final index = _questions.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final original = _questions[index];
    _questions[index] = RemoteQuizQuestion(
      id: original.id,
      topic: original.topic,
      questionEn: original.questionEn,
      questionBn: original.questionBn,
      optionsEn: original.optionsEn,
      optionsBn: original.optionsBn,
      correctIndex: original.correctIndex,
      active: active,
    );
  }

  Future<void> deleteQuestion(String id) async {
    _questions.removeWhere((item) => item.id == id);
  }
}
