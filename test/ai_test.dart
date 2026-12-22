import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobilaunch/features/chatbot/chat_screen.dart';
import 'package:mobilaunch/providers/ai_provider.dart';
import 'package:mobilaunch/providers/auth_provider.dart';
import 'package:mobilaunch/services/gemini_service.dart';
import 'package:mobilaunch/services/openai_service.dart';

import 'fakes.dart';

void main() {
  late FakeAiService ai;
  late ProviderContainer container;

  setUp(() {
    ai = FakeAiService();
    container = ProviderContainer.test(
      overrides: [
        aiServiceProvider.overrideWithValue(ai),
        systemPromptProvider.overrideWithValue('Talk like a pirate.'),
      ],
    );
  });

  List<String> conversation() => [
    for (final message in container.read(aiProvider).messages) message.text,
  ];

  test('sends the whole conversation and the instructions', () async {
    final chat = container.read(aiProvider.notifier);
    expect(await chat.sendMessage('Hello'), 'Hi!');
    ai.answer = 'I am fine.';
    await chat.sendMessage('How are you?');

    expect(ai.received.map((message) => message.text), [
      'Hello',
      'Hi!',
      'How are you?',
    ]);
    expect(ai.instructions, 'Talk like a pirate.');
    expect(conversation(), ['Hello', 'Hi!', 'How are you?', 'I am fine.']);
  });

  test('takes the message back if there is no answer', () async {
    ai.answer = null;
    final chat = container.read(aiProvider.notifier);

    await expectLater(chat.sendMessage('Hello'), throwsException);
    expect(conversation(), isEmpty);
    expect(container.read(aiProvider).isLoading, isFalse);
  });

  test('stays empty if it is cleared before the answer', () async {
    final chat = container.read(aiProvider.notifier);
    final answer = chat.sendMessage('Hello');
    chat.clear();
    await answer;

    expect(conversation(), isEmpty);
  });

  test('starts over when somebody else signs in', () async {
    final auth = FakeAuthService([]);
    final container = ProviderContainer.test(
      overrides: [
        aiServiceProvider.overrideWithValue(ai),
        authServiceProvider.overrideWithValue(auth),
      ],
    );
    container.listen(aiProvider, (_, _) {});
    await pumpEventQueue();
    await container.read(aiProvider.notifier).sendMessage('Hello');
    await auth.signIn('', '');
    await pumpEventQueue();

    expect(container.read(aiProvider).messages, isEmpty);
  });

  test('uses the service from .env', () {
    dotenv.loadFromString(envString: 'AI_PROVIDER=openai');
    expect(
      ProviderContainer.test().read(aiServiceProvider),
      isA<OpenAiService>(),
    );
    dotenv.loadFromString(envString: 'AI_PROVIDER=gemini');
    expect(
      ProviderContainer.test().read(aiServiceProvider),
      isA<GeminiService>(),
    );
  });

  testWidgets('the chat screen shows the answer', (tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ChatScreen()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Hi!'), findsOneWidget);
  });
}
