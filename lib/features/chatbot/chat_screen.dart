import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../providers/ai_provider.dart';
import 'chat_input.dart';

/// A plain chat with the AI, to build your own design on.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(aiProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              reverse: true,
              padding: const EdgeInsets.all(AppConfig.spacingM),
              children: [
                if (chat.isLoading) const Text('Thinking…'),
                for (final message in chat.messages.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppConfig.spacingM),
                    child: Text(
                      message.text,
                      textAlign: message.isUser
                          ? TextAlign.end
                          : TextAlign.start,
                    ),
                  ),
              ],
            ),
          ),
          const ChatInput(),
        ],
      ),
    );
  }
}
