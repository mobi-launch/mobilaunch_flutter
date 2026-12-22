import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/auth_provider.dart';
import '../widgets/auth_form.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _confirm() {
    // Firebase doesn't say if there is an account, so neither do we.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('If you have an account, there is an email on its way.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Choose a new password',
      fields: [
        const Text('We send you an email with a link.'),
        EmailField(_email),
      ],
      submitLabel: 'Send the link',
      onSubmit: () =>
          ref.read(authProvider.notifier).resetPassword(_email.text.trim()),
      onDone: _confirm,
    );
  }
}
