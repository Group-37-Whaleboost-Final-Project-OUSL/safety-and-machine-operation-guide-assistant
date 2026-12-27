import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/shared/widgets/top_status_bar.dart';

void main() {
  Widget wrap(Widget child, {double width = 360}) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  testWidgets('renders title, logo, and alert button by default', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(const TopStatusBar(title: 'Hello John Doe')),
    );

    expect(find.text('Hello John Doe'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byTooltip('Emergency alert'), findsOneWidget);
    expect(find.byTooltip('Close'), findsNothing);
  });

  testWidgets('shows close button when onClosePressed is provided', (
    WidgetTester tester,
  ) async {
    var closed = false;

    await tester.pumpWidget(
      wrap(
        TopStatusBar(
          title: 'Listening...',
          onClosePressed: () => closed = true,
        ),
      ),
    );

    expect(find.byTooltip('Close'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(closed, isTrue);
  });

  testWidgets('truncates long titles on a single line with ellipsis', (
    WidgetTester tester,
  ) async {
    const longTitle = 'Oil Purifier in Main Engine Room Compartment';
    await tester.pumpWidget(
      wrap(const TopStatusBar(title: longTitle), width: 320),
    );

    final textWidget = tester.widget<Text>(find.text(longTitle));
    expect(textWidget.maxLines, 1);
    expect(textWidget.overflow, TextOverflow.ellipsis);
  });

  testWidgets('fires alert and logo callbacks and can hide alert button', (
    WidgetTester tester,
  ) async {
    var alertTapped = false;
    var logoTapped = false;

    await tester.pumpWidget(
      wrap(
        TopStatusBar(
          title: 'Hello John Doe',
          onAlertPressed: () => alertTapped = true,
          onLogoPressed: () => logoTapped = true,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Emergency alert'));
    await tester.tap(find.byType(Image));
    await tester.pump();

    expect(alertTapped, isTrue);
    expect(logoTapped, isTrue);

    await tester.pumpWidget(
      wrap(
        const TopStatusBar(
          title: 'Hello John Doe',
          showAlertButton: false,
        ),
      ),
    );

    expect(find.byTooltip('Emergency alert'), findsNothing);
  });

  testWidgets('works as Scaffold.appBar', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: TopStatusBar(title: 'Listening...'),
          body: SizedBox.shrink(),
        ),
      ),
    );

    expect(find.text('Listening...'), findsOneWidget);
  });
}

