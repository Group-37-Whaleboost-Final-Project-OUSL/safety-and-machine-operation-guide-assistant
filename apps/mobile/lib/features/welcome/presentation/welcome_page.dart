import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: LayoutBuilder(
            builder: (context, size) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Background
                  Image.asset(
                    'assets/images/background.png',
                    fit: BoxFit.cover,
                  ),

                  // Logo card
                  Positioned(
                    top: size.maxHeight * 0.13,
                    left: 28,
                    right: 28,
                    child: Image.asset('assets/images/smoga_logo.png'),
                  ),

                  // Get Started button
                  Positioned(
                    bottom: size.maxHeight * 0.07,
                    left: 58,
                    right: 58,
                    height: 58,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            settings: const RouteSettings(name: loginRouteName),
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
