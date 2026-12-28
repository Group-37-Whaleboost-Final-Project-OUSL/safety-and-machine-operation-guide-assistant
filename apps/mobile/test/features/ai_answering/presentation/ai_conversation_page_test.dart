import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/ai_answering/presentation/ai_conversation_page.dart';
import 'package:mobile/main.dart';
import 'package:mobile/shared/widgets/navbar.dart';

void main() {
  testWidgets('conversation preview route closes back to welcome', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AiConversationPage.routeName);
    await tester.pumpAndSettle();

    expect(find.byType(AiConversationPage), findsOneWidget);
    expect(find.text('Say key word to Stop the conversation'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('feedback is exclusive and can be cleared', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AiConversationPage()));

    final helpful = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Helpful answer',
    );
    final unhelpful = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Unhelpful answer',
    );
    await tester.ensureVisible(helpful);
    await tester.tap(helpful);
    await tester.pump();
    expect(tester.widget<IconButton>(helpful).isSelected, isTrue);

    await tester.tap(unhelpful);
    await tester.pump();
    expect(tester.widget<IconButton>(helpful).isSelected, isFalse);
    expect(tester.widget<IconButton>(unhelpful).isSelected, isTrue);

    await tester.tap(unhelpful);
    await tester.pump();
    expect(tester.widget<IconButton>(unhelpful).isSelected, isFalse);
  });

  testWidgets(
    'editing validates input and removes an outdated example answer',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AiConversationPage()));
      await tester.tap(find.byTooltip('Edit first question'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Enter a question'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField),
        'How does the separator work?',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('You: How does the separator work?'), findsOneWidget);
      expect(find.text('AI answers are not connected yet.'), findsOneWidget);
      expect(
        find.textContaining('The Purifier bowl is a component'),
        findsNothing,
      );
      expect(find.byTooltip('Helpful answer'), findsNothing);
      expect(find.text('You: Then why it is important?'), findsOneWidget);
    },
  );

  for (final size in const [Size(240, 540), Size(360, 800), Size(800, 360)]) {
    testWidgets(
      'conversation scrolls above navigation at $size with large text',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: const EdgeInsets.only(top: 24, bottom: 24),
                textScaler: TextScaler.linear(2),
              ),
              child: child!,
            ),
            home: const AiConversationPage(),
          ),
        );
        await tester.pumpAndSettle();

        final edit = find.byTooltip('Edit follow-up question');
        await tester.ensureVisible(edit);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(edit).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(Navbar)).top),
        );
        expect(
          tester.getRect(find.byType(Navbar)).bottom,
          lessThanOrEqualTo(size.height - 24),
        );
      },
    );
  }
}
