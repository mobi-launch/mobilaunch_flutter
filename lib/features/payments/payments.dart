import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_config.dart';
import '../../providers/revenuecat_provider.dart';

/// Shows [child] to people who have paid, and a way to pay to everyone else.
///
/// Put it around a screen:
///
/// ```dart
/// PaywallGate(child: StatisticsScreen())
/// ```
///
/// To let people try something a few times first, use [runWithPaywall].
class PaywallGate extends ConsumerWidget {
  const PaywallGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(revenueCatProvider);
    if (state.isProUser) return child;
    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConfig.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppConfig.spacingM,
            children: [
              Text(
                'This is part of Pro',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              FilledButton(
                onPressed: () => showPaywall(context, ref),
                child: const Text('See the plans'),
              ),
              TextButton(
                onPressed: () => restorePurchases(context, ref),
                child: const Text('Restore purchases'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Runs [action] for people who have paid. Everyone else gets [freeLimit] tries,
/// and then the paywall.
///
/// ```dart
/// FilledButton(
///   onPressed: () => runWithPaywall(
///     context,
///     ref,
///     usageKey: 'scan_plant',
///     freeLimit: 3,
///     action: scanPlant,
///   ),
///   child: const Text('Scan'),
/// )
/// ```
///
/// Each [usageKey] has its own count. The count is stored on the phone, so it
/// starts over if somebody installs the app again.
Future<void> runWithPaywall(
  BuildContext context,
  WidgetRef ref, {
  required String usageKey,
  required FutureOr<void> Function() action,
  int freeLimit = 2,
}) async {
  await ref.read(revenueCatProvider.notifier).ready;
  if (!context.mounted) return;
  if (ref.read(revenueCatProvider).isProUser) return action();

  final preferences = SharedPreferencesAsync();
  final key = 'free_uses_$usageKey';
  final used = await preferences.getInt(key) ?? 0;
  if (used < freeLimit) {
    await action();
    await preferences.setInt(key, used + 1);
  } else if (context.mounted) {
    await showPaywall(context, ref);
  }
}

/// Opens the paywall from RevenueCat.
Future<void> showPaywall(BuildContext context, WidgetRef ref) =>
    _run(context, ref.read(revenueCatProvider.notifier).showPaywall);

/// Gives people back what they have bought. The App Store wants a button for it.
Future<void> restorePurchases(BuildContext context, WidgetRef ref) =>
    _run(context, () async {
      await ref.read(revenueCatProvider.notifier).restorePurchases();
      return ref.read(revenueCatProvider).isProUser
          ? 'Your purchase is back.'
          : 'There is nothing to restore.';
    });

/// Runs [action], and shows the text it returns or what went wrong.
Future<void> _run(
  BuildContext context,
  Future<Object?> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  String? message;
  try {
    if (await action() case final String text) message = text;
  } on RevenueCatMissing {
    message = 'RevenueCat is not connected yet. Add your keys to .env.';
  } catch (error) {
    debugPrint('$error');
    message = 'Something went wrong. Try again.';
  }
  if (message != null) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
