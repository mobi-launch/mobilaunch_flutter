import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../example_apps/ai_chatbot/ai_chatbot.dart';
import '../../example_apps/full_app_base/full_app_home.dart';
import '../../example_apps/habit_tracker_lite/habit_tracker_lite.dart';
import '../../example_apps/plant_recognizer/plant_recognizer_app.dart';
import '../../providers/revenuecat_provider.dart';
import '../../services/firebase_service.dart';
import '../auth/view/sign_in_screen.dart';
import '../chatbot/chat_screen.dart';
import '../onboarding/onboarding.dart';
import '../payments/payments.dart';
import '../settings/settings_page.dart';

/// The first screen of the kit. It shows what is connected, and opens the
/// screens and the example apps.
///
/// Delete it when you have a first screen of your own.
class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final hasRevenueCat = ref.watch(
      revenueCatProvider.select((state) => state.isConnected),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(AppConfig.spacingL),
          children: [
            const SizedBox(height: AppConfig.spacingM),
            Align(
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/icon.png',
                  width: 72,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: AppConfig.spacingL),
            Text('Your app runs', style: text.displaySmall),
            const SizedBox(height: AppConfig.spacingS),
            Text(
              'Look around, connect the services you need, and put your own '
              'first screen in lib/main.dart.',
              style: text.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            _Section('Services', [
              _Service('Firebase', isConnected: isFirebaseReady),
              _Service('RevenueCat', isConnected: hasRevenueCat),
            ]),
            _Section('Screens', [
              const _Link('Sign in', SignInScreen()),
              _Link(
                'Onboarding',
                SimpleOnboarding(onFinish: () => Navigator.of(context).pop()),
              ),
              const _Link(
                'Paywall',
                PaywallGate(
                  child: Scaffold(body: Center(child: Text('You have Pro.'))),
                ),
              ),
              const _Link('Chat', ChatScreen()),
              const _Link('Settings', SettingsPage()),
            ]),
            const _Section('Example apps', [
              _Link('Habit tracker', HabitTrackerLite()),
              _Link('AI chatbot', AIChatbotScreen()),
              _Link('Plant recognizer', _AppInApp(PlantRecognizerApp())),
              _Link('App with tabs', FullAppHome()),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Gives an example its own navigator, so signing in goes back to the first
/// screen of the example and not to the start screen.
class _AppInApp extends StatefulWidget {
  const _AppInApp(this.app);

  final Widget app;

  @override
  State<_AppInApp> createState() => _AppInAppState();
}

class _AppInAppState extends State<_AppInApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler(
      onPopWithResult: (_) => _navigator.currentState!.maybePop(),
      child: Navigator(
        key: _navigator,
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => widget.app),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.rows);

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppConfig.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppConfig.spacingS),
          Card(
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Service extends StatelessWidget {
  const _Service(this.name, {required this.isConnected});

  final String name;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(name),
      trailing: Text(
        isConnected ? 'Connected' : 'Not connected',
        style: TextStyle(
          color: isConnected ? colors.primary : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.title, this.screen);

  final String title;
  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => screen)),
    );
  }
}
