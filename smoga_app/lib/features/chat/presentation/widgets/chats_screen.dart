import 'package:material_ui/material_ui.dart';
import 'package:mobile/shared/widgets/top_status_bar.dart';

import 'widgets/chat_search_bar.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: TopStatusBar(
        title: 'Chats', // <- top status bar goes here
        onAlertPressed: () {},
      ),
      body: Column(
        children: [
          ChatSearchBar(onChanged: (query) {}),
          const Expanded(child: SizedBox()), // chat list goes here
        ],
      ),
    );
  }
}
