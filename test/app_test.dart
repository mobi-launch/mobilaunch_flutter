import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobilaunch/main.dart';
import 'package:mobilaunch/services/firebase_service.dart';

/// Starts the app the way it is in a new clone: with the real services, and
/// without any keys.
Future<void> startApp(WidgetTester tester) async {
  dotenv.loadFromString(envString: File('.env.example').readAsStringSync());
  await tester.pumpWidget(const ProviderScope(child: MobiLaunchApp()));
  await tester.pumpAndSettle();
}

Future<void> open(WidgetTester tester, String name) async {
  final link = find.widgetWithText(ListTile, name);
  await tester.scrollUntilVisible(link, 200);
  await tester.ensureVisible(link);
  await tester.pump();
  await tester.tap(link);
  // Not pumpAndSettle, because a loading screen never settles.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('starts without any keys', (tester) async {
    await startApp(tester);

    expect(find.text('Your app runs'), findsOneWidget);
    expect(find.text('Not connected'), findsNWidgets(2));
  });

  // Each link on the start screen, with a text from the screen it opens.
  const screens = {
    'Sign in': 'Welcome back',
    'Onboarding': 'Welcome people here',
    'Paywall': 'This is part of Pro',
    'Chat': 'Write a message',
    'Settings': 'Restore purchases',
    'Habit tracker': 'New habit',
    'AI chatbot': 'What do you want to know?',
    'Plant recognizer': 'Welcome people here',
    'App with tabs': 'Put your first page here.',
  };
  for (final MapEntry(key: name, value: text) in screens.entries) {
    testWidgets('opens "$name" without any keys', (tester) async {
      await startApp(tester);
      await open(tester, name);

      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('says that Firebase is missing when you sign in', (tester) async {
    await startApp(tester);
    await open(tester, 'Sign in');
    await tester.enterText(find.byType(TextField).first, 'ada@example.com');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text(firebaseMissingMessage), findsOneWidget);
  });

  for (final name in ['Apple', 'Google']) {
    testWidgets('says that Firebase is missing with $name', (tester) async {
      await startApp(tester);
      await open(tester, 'Sign in');
      await tester.tap(find.text('Continue with $name'));
      await tester.pumpAndSettle();

      expect(find.text(firebaseMissingMessage), findsOneWidget);
    });
  }

  testWidgets('says that Firebase is missing when you chat', (tester) async {
    await startApp(tester);
    await open(tester, 'Chat');
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text(firebaseMissingMessage), findsOneWidget);
  });

  testWidgets('says that RevenueCat is missing on the paywall', (tester) async {
    await startApp(tester);
    await open(tester, 'Paywall');
    await tester.tap(find.text('See the plans'));
    await tester.pumpAndSettle();

    expect(find.textContaining('RevenueCat is not connected'), findsOneWidget);
  });
}
