import 'package:introduction_screen/introduction_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Onboarding pages, ready for your own text and pictures.
class SimpleOnboarding extends StatelessWidget {
  const SimpleOnboarding({super.key, required this.onFinish});

  /// Runs after the last page, or when somebody skips.
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final decoration = PageDecoration(
      titleTextStyle: theme.textTheme.headlineMedium!,
      bodyTextStyle: theme.textTheme.bodyLarge!.copyWith(
        color: colors.onSurfaceVariant,
      ),
    );

    PageViewModel page(IconData icon, String title, String body) =>
        PageViewModel(
          title: title,
          body: body,
          image: Icon(icon, size: 120, color: colors.primary),
          decoration: decoration,
        );

    return IntroductionScreen(
      globalBackgroundColor: colors.surface,
      pages: [
        page(
          Icons.waving_hand_outlined,
          'Welcome people here',
          'Say what the app helps them with.',
        ),
        page(
          Icons.auto_awesome_outlined,
          'Show the best part',
          'One page for each thing is enough.',
        ),
        page(
          Icons.check_circle_outline,
          'Get them started',
          'Tell them what happens next.',
        ),
      ],
      showSkipButton: true,
      skip: const Text('Skip'),
      next: const Text('Next'),
      done: const Text('Done'),
      onDone: onFinish,
      onSkip: onFinish,
      dotsDecorator: DotsDecorator(
        color: colors.outline,
        activeColor: colors.primary,
      ),
    );
  }
}
