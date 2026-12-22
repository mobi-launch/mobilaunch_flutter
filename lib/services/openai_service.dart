import 'package:cloud_functions/cloud_functions.dart';

import 'ai_service.dart';

/// Talks to OpenAI through the Cloud Function in `functions/index.js`, which
/// keeps the key.
///
/// The function has its own instructions, so nobody can change them and use
/// your key for something else.
class OpenAiService implements AiService {
  @override
  Future<String> reply(
    List<ChatMessage> messages, {
    required String instructions,
  }) async {
    final result = await FirebaseFunctions.instance.httpsCallable('chat').call({
      'messages': [
        for (final message in messages)
          {
            'role': message.isUser ? 'user' : 'assistant',
            'content': message.text,
          },
      ],
    });
    return result.data as String;
  }
}
