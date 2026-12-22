import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/auth_provider.dart';

/// Shows one screen to people who are signed in and another to everyone else.
///
/// Put it at the top of the app, or around the parts that need an account:
///
/// ```dart
/// AuthWrapper(
///   signedInBuilder: (context) => const HomeScreen(),
///   signedOutBuilder: (context) => const SignInScreen(),
/// )
/// ```
class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({
    super.key,
    required this.signedInBuilder,
    required this.signedOutBuilder,
  });

  final WidgetBuilder signedInBuilder;
  final WidgetBuilder signedOutBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user.isLoading && !user.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return user.value == null
        ? signedOutBuilder(context)
        : signedInBuilder(context);
  }
}
