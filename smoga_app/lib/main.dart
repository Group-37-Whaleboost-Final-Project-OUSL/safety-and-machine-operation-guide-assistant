import 'package:flutter/material.dart';

// Change this if your logo has a different name or folder.
const logoPath = 'assets/images/smoga_logo.png';

void main() => runApp(const SmogaApp());

class SmogaApp extends StatelessWidget {
  const SmogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMOGA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF151515),
      ),
      home: const ChatHistoryScreen(),
    );
  }
}

class Chat {
  const Chat(this.title, this.time);
  final String title;
  final String time;
}

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  final List<Chat> _chats = [
    const Chat('Oil Purifier in Marine Engine Room', '1 minute ago'),
    const Chat('Advantages of Oil Purifier Systems', '1 day ago'),
    const Chat('Guide to Fix this Machine Fault', '2 days ago'),
  ];

  String _query = '';
  int _tab = 1; // chat tab is selected

  @override
  Widget build(BuildContext context) {
    final results = _chats
        .where((c) => c.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            // Circles behind the page. Delete this line to remove them.
            const Positioned.fill(child: CustomPaint(painter: CirclePainter())),
            Column(
              children: [
                _header(),
                _search(),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, i) => _chatTile(results[i]),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 12,
              child: FloatingActionButton.small(
                shape: const CircleBorder(),
                backgroundColor: const Color(0xFFB0B0B0),
                foregroundColor: const Color(0xFF151515),
                onPressed: () {},
                child: const Icon(Icons.priority_high),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Image.asset(
            logoPath,
            width: 90,
            height: 90,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) => const SizedBox(
              width: 90,
              height: 90,
              child: Icon(Icons.anchor, size: 56, color: Colors.cyan),
            ),
          ),
          const Expanded(
            child: Text(
              'Chats',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            width: 90,
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.report_gmailerrorred,
                    color: Colors.red, size: 28),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _search() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: Color(0xFF9A9A9A)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: const Color(0xFF6A6A6A),
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }

  Widget _chatTile(Chat chat) {
    return ListTile(
      dense: true,
      horizontalTitleGap: 8,
      titleAlignment: ListTileTitleAlignment.top,
      leading: const Icon(Icons.textsms, size: 20, color: Colors.grey),
      title: Text(
        chat.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(chat.time, style: const TextStyle(fontSize: 13)),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: () => setState(() => _chats.remove(chat)),
      ),
      onTap: () {},
    );
  }

  Widget _bottomBar() {
    const icons = [
      Icons.add,
      Icons.textsms,
      Icons.description,
      Icons.settings,
      Icons.person,
    ];
    return SafeArea(
      child: Container(
        height: 60,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        decoration: BoxDecoration(
          color: const Color(0xFF4F7693),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < icons.length; i++)
              IconButton(
                iconSize: 30,
                color: const Color(0xFFD0D0D0),
                style: IconButton.styleFrom(
                  backgroundColor:
                      i == _tab ? const Color(0x66000000) : null,
                ),
                icon: Icon(icons[i]),
                onPressed: () => setState(() => _tab = i),
              ),
          ],
        ),
      ),
    );
  }
}

class CirclePainter extends CustomPainter {
  const CirclePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x40FFFFFF);

    // Positions as a fraction of the screen width and height.
    const centres = [
      Offset(0.17, 0.09),
      Offset(0.95, 0.04),
      Offset(0.29, 0.33),
      Offset(0.95, 0.33),
      Offset(0.00, 0.52),
      Offset(0.62, 0.65),
      Offset(0.45, 0.77),
      Offset(0.83, 0.85),
    ];

    for (final c in centres) {
      canvas.drawCircle(
        Offset(c.dx * size.width, c.dy * size.height),
        size.width * 0.125,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
