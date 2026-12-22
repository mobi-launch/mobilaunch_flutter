import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ai_service.dart';
import '../services/gemini_service.dart';
import '../services/openai_service.dart';
import 'auth_provider.dart';

/// Gemini, unless `.env` says `AI_PROVIDER=openai`.
final aiServiceProvider = Provider<AiService>(
  (ref) => dotenv.maybeGet('AI_PROVIDER') == 'openai'
      ? OpenAiService()
      : GeminiService(),
);

/// The instructions Gemini gets together with every message. For OpenAI, they
/// are in `functions/index.js`.
final systemPromptProvider = Provider(
  (ref) =>
      'You are a helpful assistant in a mobile app. Keep your answers short.',
);

/// The conversation with the AI.
final aiProvider = NotifierProvider<AiNotifier, AiState>(AiNotifier.new);

class AiState {
  const AiState({this.messages = const [], this.isLoading = false});

  final List<ChatMessage> messages;
  final bool isLoading;
}

class AiNotifier extends Notifier<AiState> {
  @override
  AiState build() {
    // Start over when somebody else signs in, so nobody sees their messages.
    ref.watch(authProvider.select((user) => user.value?.uid));
    return const AiState();
  }

  /// Sends a message together with the ones before it, and returns the answer.
  ///
  /// If it fails, the message is taken out of the conversation again.
  Future<String> sendMessage(String text) async {
    final before = state.messages;
    final messages = [...before, ChatMessage(text, isUser: true)];
    state = AiState(messages: messages, isLoading: true);

    // If the conversation was cleared while we waited, leave it empty.
    bool isCurrent() => identical(state.messages, messages);

    try {
      final answer = await ref
          .read(aiServiceProvider)
          .reply(messages, instructions: ref.read(systemPromptProvider));
      if (isCurrent()) {
        state = AiState(
          messages: [...messages, ChatMessage(answer, isUser: false)],
        );
      }
      return answer;
    } catch (_) {
      if (isCurrent()) state = AiState(messages: before);
      rethrow;
    }
  }

  void clear() => state = const AiState();
}
