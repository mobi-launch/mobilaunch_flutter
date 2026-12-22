import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../providers/ai_provider.dart';
import '../../services/firebase_service.dart';

/// The text field and the send button of a chat.
class ChatInput extends ConsumerStatefulWidget {
  const ChatInput({super.key, this.controller});

  /// Only needed if something else should be able to fill in the field.
  final TextEditingController? controller;

  @override
  ConsumerState<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends ConsumerState<ChatInput> {
  late final _text = widget.controller ?? TextEditingController();
  String? _error;

  @override
  void dispose() {
    if (widget.controller == null) _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _text.text.trim();
    if (message.isEmpty || ref.read(aiProvider).isLoading) return;
    _text.clear();
    setState(() => _error = null);
    try {
      await ref.read(aiProvider.notifier).sendMessage(message);
    } catch (error) {
      debugPrint('$error');
      if (!mounted) return;
      // Give the message back, so they can try again.
      if (_text.text.isEmpty) _text.text = message;
      setState(() {
        _error = switch (error) {
          FirebaseException(code: 'no-app') => firebaseMissingMessage,
          FirebaseException(code: 'unauthenticated') => 'Sign in first.',
          _ => 'There was no answer. Try again.',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(aiProvider).isLoading;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConfig.spacingM),
        child: Row(
          spacing: AppConfig.spacingS,
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                decoration: InputDecoration(
                  hintText: 'Write a message',
                  errorText: _error,
                  errorMaxLines: 3,
                ),
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
              ),
            ),
            IconButton.filled(
              onPressed: isLoading ? null : _send,
              tooltip: 'Send',
              icon: const Icon(Icons.arrow_upward),
            ),
          ],
        ),
      ),
    );
  }
}
