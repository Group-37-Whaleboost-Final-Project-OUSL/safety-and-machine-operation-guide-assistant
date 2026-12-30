import 'package:material_ui/material_ui.dart';

import '../../features/ai_answering/presentation/ai_answering_page.dart';
import '../../features/ai_answering/presentation/ai_conversation_page.dart';
import '../../features/ai_answering/presentation/ai_procedure_page.dart';

/// Registers the AI answering feature's destinations.
abstract final class AppRouter {
  static final Map<String, WidgetBuilder> routes =
      Map<String, WidgetBuilder>.unmodifiable({
        AiAnsweringPage.routeName: (_) => const AiAnsweringPage(),
        AiConversationPage.routeName: (_) => const AiConversationPage(),
        AiProcedurePage.routeName: (_) => const AiProcedurePage(),
      });
}
