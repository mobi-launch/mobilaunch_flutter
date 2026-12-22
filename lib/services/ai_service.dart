class ChatMessage {
  const ChatMessage(this.text, {required this.isUser});

  final String text;

  /// False if the AI wrote it.
  final bool isUser;
}

/// A service that can answer a conversation.
abstract interface class AiService {
  Future<String> reply(
    List<ChatMessage> messages, {
    required String instructions,
  });
}
