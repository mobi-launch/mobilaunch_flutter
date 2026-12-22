import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobilaunch/data/models/auth_user.dart';
import 'package:mobilaunch/features/payments/payments.dart';
import 'package:mobilaunch/providers/auth_provider.dart';
import 'package:mobilaunch/providers/revenuecat_provider.dart';
import 'package:mobilaunch/providers/user_provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';

const package = Package(
  'monthly',
  PackageType.monthly,
  StoreProduct('monthly', '', 'Monthly', 5, r'$5', 'USD'),
  PresentedOfferingContext('default', null, null),
);

void main() {
  late FakeRevenueCatService store;
  late FakeAuthService auth;

  void setUpFakes({bool hasKey = true, bool hasPaid = false, AuthUser? user}) {
    store = FakeRevenueCatService(hasKey: hasKey, hasPaid: hasPaid);
    auth = FakeAuthService([], currentUser: user);
  }

  setUp(() {
    setUpFakes();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('revenueCatProvider', () {
    Future<ProviderContainer> start() async {
      final container = ProviderContainer.test(
        overrides: [
          revenueCatServiceProvider.overrideWithValue(store),
          authServiceProvider.overrideWithValue(auth),
          userRepositoryProvider.overrideWithValue(FakeUserRepository([])),
        ],
      );
      container.listen(revenueCatProvider, (_, _) {});
      await pumpEventQueue();
      return container;
    }

    test('knows who has paid', () async {
      setUpFakes(hasPaid: true);
      final state = (await start()).read(revenueCatProvider);

      expect(state.isProUser, isTrue);
      expect(state.isLoading, isFalse);
    });

    test('is not connected without a key', () async {
      setUpFakes(hasKey: false);
      final container = await start();

      expect(container.read(revenueCatProvider).isConnected, isFalse);
      expect(
        container.read(revenueCatProvider.notifier).showPaywall(),
        throwsA(isA<RevenueCatMissing>()),
      );
    });

    test('unlocks the app after a purchase', () async {
      final container = await start();
      final store = container.read(revenueCatProvider.notifier);

      expect(await store.purchasePackage(package), isTrue);
      expect(container.read(revenueCatProvider).isProUser, isTrue);
    });

    test('closing the payment sheet is not an error', () async {
      final container = await start();
      store.error = PlatformException(
        code: '${PurchasesErrorCode.purchaseCancelledError.index}',
      );

      expect(
        await container
            .read(revenueCatProvider.notifier)
            .purchasePackage(package),
        isFalse,
      );
    });

    test('follows the account', () async {
      final container = await start();
      await container.read(authProvider.notifier).signIn('', '');
      await pumpEventQueue();
      await container.read(authProvider.notifier).signOut();
      await pumpEventQueue();

      expect(store.log, ['log out', 'log in ada', 'log out']);
    });

    test('connects somebody who was already signed in', () async {
      setUpFakes(user: ada);
      await start();
      expect(store.log, ['log in ada']);
    });
  });

  testWidgets('people who have paid never use up their tries', (tester) async {
    setUpFakes(hasPaid: true);
    var scans = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          revenueCatServiceProvider.overrideWithValue(store),
          authServiceProvider.overrideWithValue(auth),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => runWithPaywall(
                context,
                ref,
                usageKey: 'scan',
                freeLimit: 0,
                action: () => scans++,
              ),
              child: const Text('Scan'),
            ),
          ),
        ),
      ),
    );
    // The first tap is also the first time the app asks RevenueCat.
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(scans, 1);
    expect(store.log, isNot(contains('paywall')));
  });

  group('the paywall', () {
    Future<void> pumpApp(WidgetTester tester, Widget home) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            revenueCatServiceProvider.overrideWithValue(store),
            authServiceProvider.overrideWithValue(auth),
          ],
          child: MaterialApp(home: Scaffold(body: home)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('covers what people have to pay for', (tester) async {
      await pumpApp(tester, const PaywallGate(child: Text('Statistics')));
      expect(find.text('Statistics'), findsNothing);

      await tester.tap(find.text('See the plans'));
      expect(store.log, contains('paywall'));
    });

    testWidgets('lets people in when they have paid', (tester) async {
      setUpFakes(hasPaid: true);
      await pumpApp(tester, const PaywallGate(child: Text('Statistics')));
      expect(find.text('Statistics'), findsOneWidget);
    });

    testWidgets('opens after the free tries', (tester) async {
      var scans = 0;
      await pumpApp(
        tester,
        Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => runWithPaywall(
              context,
              ref,
              usageKey: 'scan',
              freeLimit: 2,
              action: () => scans++,
            ),
            child: const Text('Scan'),
          ),
        ),
      );

      for (var i = 0; i < 3; i++) {
        expect(store.log, isNot(contains('paywall')));
        await tester.tap(find.text('Scan'));
        await tester.pumpAndSettle();
      }
      expect(scans, 2);
      expect(store.log, contains('paywall'));
    });
  });
}
