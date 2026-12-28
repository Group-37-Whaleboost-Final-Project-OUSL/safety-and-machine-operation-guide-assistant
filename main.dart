import 'package:material_ui/material_ui.dart';

import 'views/pages/welcome_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'SMOGA',
      debugShowCheckedModeBanner: false,
      home: WelcomePage(),
    );
  }
}
