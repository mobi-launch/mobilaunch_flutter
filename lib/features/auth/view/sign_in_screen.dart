import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/auth_provider.dart';
import '../widgets/auth_form.dart';
import 'reset_password_screen.dart';
import 'sign_up_screen.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Welcome back',
      fields: [EmailField(_email), PasswordField(_password)],
      submitLabel: 'Sign in',
      onSubmit: () => ref
          .read(authProvider.notifier)
          .signIn(_email.text.trim(), _password.text),
      showProviders: true,
      footer: [
        TextButton(
          onPressed: () => _open(const ResetPasswordScreen()),
          child: const Text('Forgot your password?'),
        ),
        TextButton(
          onPressed: () => _open(const SignUpScreen()),
          child: const Text('Create an account'),
        ),
      ],
    );
  }
}
