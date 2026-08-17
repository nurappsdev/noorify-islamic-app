import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:first_project/core/utils/stream_utils.dart';
import 'package:first_project/features/chat/models/chat_message.dart';
import 'package:first_project/features/chat/models/chat_user.dart';

/// Thrown by [ChatService.sendMessage] when the same check-in question has
/// already been sent in this conversation today. Each question may be sent at
/// most once per calendar day.
class QuestionAlreadySentTodayException implements Exception {
  const QuestionAlreadySentTodayException();
}

class ChatService {
  ChatService._();

  static final ChatService instance = ChatService._();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  final Map<String, List<ChatMessage>> _localMessages = {};

  String? get currentUid => _auth.currentUser?.uid;

  /// Deterministic chat document id for a pair of users. Sorting the two uids
  /// guarantees both participants resolve to the same document regardless of
  /// who opens the conversation first.
  String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  /// Live stream of every registered user except the signed-in one,
  /// sorted by display name.
  Stream<List<ChatUser>> watchUsers() {
    if (!_firebaseReady) return broadcastValueStream(const <ChatUser>[]);
    return broadcastValueStream(const <ChatUser>[]);
  }

  /// Live stream of the conversation with [otherUid], newest message first.
  Stream<List<ChatMessage>> watchMessages(String otherUid) {
    final me = currentUid;
    if (me == null || !_firebaseReady) {
      return broadcastValueStream(const <ChatMessage>[]);
    }

    final chatId = chatIdFor(me, otherUid);
    return broadcastValueStream(
      List<ChatMessage>.from(_localMessages[chatId] ?? const <ChatMessage>[]),
    );
  }

  /// Sends [text] to [otherUid]. Writes the message and updates the parent
  /// chat summary atomically so the conversation list stays in sync.
  ///
  /// The message is stored as a question with a pending (null) answer; the
  /// recipient can fill it in later.
  ///
  /// A given question may only be sent once per calendar day in a conversation.
  /// If the same question has already been sent today, this throws a
  /// [QuestionAlreadySentTodayException] without writing anything.
  Future<void> sendMessage({
    required String otherUid,
    required String text,
  }) async {
    final me = currentUid;
    final trimmed = text.trim();
    if (me == null || !_firebaseReady || trimmed.isEmpty) return;

    final chatId = chatIdFor(me, otherUid);

    // Guard against sending the same question twice on the same day.
    if (_sentToday(chatId, trimmed)) {
      throw const QuestionAlreadySentTodayException();
    }

    final messages = _localMessages.putIfAbsent(chatId, () => <ChatMessage>[]);
    messages.insert(
      0,
      ChatMessage(
        id: 'local_${DateTime.now().microsecondsSinceEpoch}',
        senderId: me,
        text: trimmed,
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Whether a question equal to [text] has already been sent in [chatRef]
  /// since local midnight. Filters by [text] in memory so the query only needs
  /// the single-field `createdAt` index.
  bool _sentToday(String chatId, String text) {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return (_localMessages[chatId] ?? const <ChatMessage>[]).any(
      (message) =>
          message.text == text &&
          (message.createdAt == null ||
              !message.createdAt!.isBefore(startOfDay)),
    );
  }

  /// Records the recipient's Yes/No [answer] to a question [messageId].
  /// Only the user who did *not* send the question should call this.
  Future<void> answerMessage({
    required String otherUid,
    required String messageId,
    required String answer,
  }) async {
    final me = currentUid;
    if (me == null || !_firebaseReady) return;

    final chatId = chatIdFor(me, otherUid);
    final messages = _localMessages[chatId];
    if (messages == null) return;
    final index = messages.indexWhere((message) => message.id == messageId);
    if (index == -1) return;
    final original = messages[index];
    messages[index] = ChatMessage(
      id: original.id,
      senderId: original.senderId,
      text: original.text,
      answer: answer,
      createdAt: original.createdAt,
    );
  }
}
