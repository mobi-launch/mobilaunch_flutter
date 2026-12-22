import 'package:firebase_ai/firebase_ai.dart';

import '../config/app_config.dart';
import 'ai_service.dart';

/// Talks to Gemini through Firebase AI Logic, so there is no key in the app.
class GeminiService implements AiService {
  @override
  Future<String> reply(
    List<ChatMessage> messages, {
    required String instructions,
  }) async {
    final model = FirebaseAI.googleAI().generativeModel(
      model: AppConfig.geminiModel,
      systemInstruction: Content.system(instructions),
    );
    final response = await model.generateContent([
      for (final message in messages)
        message.isUser
            ? Content.text(message.text)
            : Content.model([TextPart(message.text)]),
    ]);
    return response.text ?? '';
  }
}
