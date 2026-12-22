import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/app_config.dart';
import '../../../providers/auth_provider.dart';
import '../tools/auth_errors.dart';

/// The layout that sign-in, sign-up and password reset share. It shows errors,
/// and a spinner while it waits.
class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    this.onDone,
    this.showProviders = false,
    this.footer = const [],
  });

  final String title;
  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;

  /// Runs when it went well. Goes back to the first screen if you leave it out.
  final VoidCallback? onDone;

  /// Whether to show the buttons for Google and Apple.
  final bool showProviders;
  final List<Widget> footer;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await action();
      if (!mounted) return;
      final onDone = widget.onDone;
      if (onDone != null) {
        onDone();
      } else {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (error) {
      debugPrint('$error');
      if (!mounted || isSignInCancelled(error)) return;
      setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) _run(widget.onSubmit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = ref.read(authProvider.notifier);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConfig.spacingL),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppConfig.spacingM,
                    children: [
                      Text(widget.title, style: theme.textTheme.headlineLarge),
                      ...widget.fields,
                      if (_error case final error?)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      FilledButton(
                        onPressed: _isLoading ? null : _submit,
                        child: _isLoading
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(widget.submitLabel),
                      ),
                      if (widget.showProviders) ...[
                        OutlinedButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => _run(auth.signInWithApple),
                          icon: const Icon(Icons.apple, size: 24),
                          label: const Text('Continue with Apple'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => _run(auth.signInWithGoogle),
                          icon: Image.asset('assets/google.png', height: 20),
                          label: const Text('Continue with Google'),
                        ),
                      ],
                      ...widget.footer,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NameField extends StatelessWidget {
  const NameField(this.controller, {super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Name'),
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.name],
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Enter your name.' : null,
    );
  }
}

class EmailField extends StatelessWidget {
  const EmailField(this.controller, {super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Email'),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      autofillHints: const [AutofillHints.email],
      validator: (value) => value != null && value.contains('@')
          ? null
          : 'Enter your email address.',
    );
  }
}

class PasswordField extends StatelessWidget {
  const PasswordField(this.controller, {super.key, this.isNew = false});

  final TextEditingController controller;

  /// True when people choose a password, false when they type one they have.
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      autofillHints: [
        isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      validator: (value) {
        if (value == null || value.isEmpty) return 'Enter your password.';
        if (isNew && value.length < 6) return 'Use at least 6 characters.';
        return null;
      },
    );
  }
}
