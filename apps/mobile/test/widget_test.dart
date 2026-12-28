import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/ai_answering/presentation/ai_answering_page.dart';
import 'package:mobile/main.dart';
import 'package:mobile/shared/widgets/navbar.dart';
import 'package:mobile/shared/widgets/top_status_bar.dart';

void main() {
  testWidgets('AI answering route opens and closes back to welcome', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.pushNamed(AiAnsweringPage.routeName);
    await tester.pumpAndSettle();
    expect(find.byType(TopStatusBar), findsOneWidget);
    expect(find.byType(Navbar), findsOneWidget);
    expect(find.text('How can I help you'), findsOneWidget);

    // The screen must not pretend to capture audio before voice is connected.
    await tester.tap(find.byTooltip('Use microphone'));
    await tester.pumpAndSettle();
    expect(find.text('Voice input is not connected yet.'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.byType(AiAnsweringPage), findsNothing);
  });

  for (final size in const [Size(240, 540), Size(360, 800), Size(800, 360)]) {
    testWidgets('AI answering fits $size with large text and safe insets', (
      WidgetTester tester,
    ) async {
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
          home: const AiAnsweringPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final navigationBounds = tester.getRect(find.byType(Navbar));
      expect(navigationBounds.bottom, lessThanOrEqualTo(size.height - 24));
      expect(navigationBounds.left, greaterThanOrEqualTo(0));
      expect(navigationBounds.right, lessThanOrEqualTo(size.width));
    });
  }
}
