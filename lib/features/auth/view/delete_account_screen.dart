import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/auth_provider.dart';
import '../widgets/auth_form.dart';

/// Lets people delete their account, which both stores require. They have to
/// sign in once more first.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usesPassword = ref.watch(authProvider).value?.usesPassword ?? false;
    return AuthForm(
      title: 'Delete your account',
      fields: [
        Text(
          'This deletes your account and everything you have saved. You '
          "can't undo it.\n\n"
          '${usesPassword ? 'Enter your password' : 'Sign in once more'} to '
          'confirm. A subscription goes on until you cancel it in the store.',
        ),
        if (usesPassword) PasswordField(_password),
      ],
      submitLabel: 'Delete my account',
      onSubmit: () => ref
          .read(authProvider.notifier)
          .deleteAccount(password: _password.text),
    );
  }
}
