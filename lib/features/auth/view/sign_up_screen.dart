import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/auth_provider.dart';
import '../widgets/auth_form.dart';
import 'sign_in_screen.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Create an account',
      fields: [
        NameField(_name),
        EmailField(_email),
        PasswordField(_password, isNew: true),
      ],
      submitLabel: 'Create account',
      onSubmit: () => ref
          .read(authProvider.notifier)
          .register(_email.text.trim(), _password.text, _name.text.trim()),
      showProviders: true,
      footer: [
        TextButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SignInScreen())),
          child: const Text('I already have an account'),
        ),
      ],
    );
  }
}
