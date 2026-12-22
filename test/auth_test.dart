import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobilaunch/data/models/auth_user.dart';
import 'package:mobilaunch/features/auth/tools/auth_errors.dart';
import 'package:mobilaunch/features/auth/tools/auth_wrapper.dart';
import 'package:mobilaunch/features/auth/view/sign_in_screen.dart';
import 'package:mobilaunch/providers/auth_provider.dart';
import 'package:mobilaunch/providers/user_provider.dart';

import 'fakes.dart';

void main() {
  late List<String> log;
  late FakeAuthService auth;
  late FakeUserRepository users;

  void setUpFakes({AuthUser? user}) {
    log = [];
    auth = FakeAuthService(log, currentUser: user);
    users = FakeUserRepository(log);
  }

  setUp(setUpFakes);

  group('authProvider', () {
    ProviderContainer container() => ProviderContainer.test(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        userRepositoryProvider.overrideWithValue(users),
      ],
    );

    test('saves the name of somebody who registers', () async {
      await container()
          .read(authProvider.notifier)
          .register('new@example.com', 'secret', 'Grace');

      expect(users.profiles['new']?.displayName, 'Grace');
    });

    test('keeps the profile of somebody who comes back', () async {
      await users.update('ada', displayName: 'Countess');
      await container().read(authProvider.notifier).signIn('', '');

      expect(users.profiles['ada']?.displayName, 'Countess');
    });

    test('lets people in if the profile could not be saved', () async {
      users.error = firebaseError('unavailable');
      await container().read(authProvider.notifier).signIn('', '');
      expect(auth.currentUser, ada);

      // The app tries again the next time it starts.
      users.error = null;
      container().read(authProvider);
      await pumpEventQueue();
      expect(users.profiles['ada']?.email, 'ada@example.com');
    });

    test('deletes the data before the account', () async {
      setUpFakes(user: ada);
      await container().read(authProvider.notifier).deleteAccount();

      expect(log, [
        'sign in again',
        'delete data',
        'delete account with apple-code',
      ]);
    });

    test('deletes nothing if the password is wrong', () async {
      setUpFakes(user: ada);
      auth.error = firebaseError('wrong-password');

      await expectLater(
        container().read(authProvider.notifier).deleteAccount(password: 'no'),
        throwsA(auth.error),
      );
      expect(log, ['sign in again']);
    });
  });

  group('the sign-in screen', () {
    Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          userRepositoryProvider.overrideWithValue(users),
        ],
        child: MaterialApp(
          home: AuthWrapper(
            signedInBuilder: (_) => const Text('Home'),
            signedOutBuilder: (_) => const SignInScreen(),
          ),
        ),
      ),
    );

    Future<void> signIn(WidgetTester tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'ada@example.com');
      await tester.enterText(find.byType(TextField).last, 'secret');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
    }

    testWidgets('gives way to the app', (tester) async {
      await signIn(tester);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('says what went wrong', (tester) async {
      auth.error = firebaseError('invalid-credential');
      await signIn(tester);
      expect(find.text('The email or the password is wrong.'), findsOneWidget);
    });

    testWidgets('gives way to the app after signing up', (tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create an account'));
      await tester.tap(find.text('Create an account'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Grace');
      await tester.enterText(find.byType(TextField).at(1), 'new@example.com');
      await tester.enterText(find.byType(TextField).at(2), 'secret');
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
    });
  });

  test('closing the sign-in window is not an error', () {
    const closed = GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled,
    );
    expect(isSignInCancelled(closed), isTrue);
    expect(isSignInCancelled(firebaseError('canceled')), isTrue);
    expect(isSignInCancelled(firebaseError('wrong-password')), isFalse);
  });
}
