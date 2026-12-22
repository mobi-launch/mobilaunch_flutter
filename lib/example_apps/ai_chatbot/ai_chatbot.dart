import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../features/chatbot/chat_input.dart';
import '../../providers/ai_provider.dart';
import '../../services/ai_service.dart';

/// A finished chat, with suggestions, bubbles and formatted answers.
class AIChatbotScreen extends ConsumerStatefulWidget {
  const AIChatbotScreen({super.key});

  @override
  ConsumerState<AIChatbotScreen> createState() => _AIChatbotScreenState();
}

class _AIChatbotScreenState extends ConsumerState<AIChatbotScreen> {
  static const _suggestions = [
    'What can you help me with?',
    'Give me three ideas for dinner',
    'Explain how a rainbow forms',
  ];

  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _confirmClear() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear the conversation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (shouldClear ?? false) ref.read(aiProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(aiProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant'),
        actions: [
          if (chat.messages.isNotEmpty)
            IconButton(
              onPressed: _confirmClear,
              tooltip: 'Clear the conversation',
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chat.messages.isEmpty
                ? _Suggestions(
                    _suggestions,
                    onSelected: (question) => _input.text = question,
                  )
                : ListView(
                    reverse: true,
                    padding: const EdgeInsets.all(AppConfig.spacingM),
                    children: [
                      if (chat.isLoading)
                        const _Bubble(ChatMessage('Thinking…', isUser: false)),
                      for (final message in chat.messages.reversed)
                        _Bubble(message),
                    ],
                  ),
          ),
          ChatInput(controller: _input),
        ],
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions(this.questions, {required this.onSelected});

  final List<String> questions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConfig.spacingL),
      children: [
        Text(
          'What do you want to know?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppConfig.spacingL),
        for (final question in questions)
          Padding(
            padding: const EdgeInsets.only(bottom: AppConfig.spacingS),
            child: Card(
              child: ListTile(
                title: Text(question),
                onTap: () => onSelected(question),
              ),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.bodyLarge!.copyWith(
      color: message.isUser ? colors.onPrimary : colors.onSurface,
    );

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConfig.spacingM),
        padding: const EdgeInsets.all(AppConfig.spacingM),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: message.isUser ? colors.primary : colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        ),
        child: message.isUser
            ? Text(message.text, style: style)
            // The AI formats its answers with Markdown.
            : MarkdownBody(
                data: message.text,
                styleSheet: MarkdownStyleSheet(
                  p: style,
                  listBullet: style,
                  h1: theme.textTheme.titleLarge,
                  h2: theme.textTheme.titleLarge,
                  h3: theme.textTheme.titleMedium,
                  code: style.copyWith(fontFamily: 'monospace'),
                  codeblockDecoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppConfig.borderRadius),
                  ),
                ),
              ),
      ),
    );
  }
}
