import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/ai_answering/presentation/ai_procedure_page.dart';
import 'package:mobile/features/auth/presentation/login_screen.dart';
import 'package:mobile/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:mobile/features/welcome/presentation/welcome_page.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('Get Started opens login and back returns to welcome', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    final loginContext = tester.element(find.byType(LoginScreen));
    expect(ModalRoute.of(loginContext)!.settings.name, loginRouteName);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('procedure route opens and closes back to welcome', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AiProcedurePage.routeName);
    await tester.pumpAndSettle();
    expect(find.byType(AiProcedurePage), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.byType(AiProcedurePage), findsNothing);
  });
}
