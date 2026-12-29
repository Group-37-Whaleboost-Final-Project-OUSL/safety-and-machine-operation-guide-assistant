import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/navbar.dart';
import '../../../shared/widgets/top_status_bar.dart';

/// Screen displayed while the AI assistant is waiting for a wake word or
/// user prompt via voice or camera input.
class AiAnsweringPage extends StatelessWidget {
  const AiAnsweringPage({
    super.key,
    this.onCameraPressed,
    this.onMicrophonePressed,
    this.onAlertPressed,
    this.conversationContent,
  });

  /// Named route path for navigating to this page.
  static const routeName = '/ai-answering';

  /// Callback invoked when the camera input button is tapped.
  final VoidCallback? onCameraPressed;

  /// Callback invoked when the microphone input button is tapped.
  final VoidCallback? onMicrophonePressed;

  /// Callback invoked when the emergency alert button in the top bar is tapped.
  final VoidCallback? onAlertPressed;

  /// Optional conversation view displayed in place of the greeting.
  final Widget? conversationContent;

  /// Shows a temporary message when an action is not wired up yet.
  void _showUnavailableMessage(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is not connected yet.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TopStatusBar.defaultBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Decorative background layer; excluded from pointer hits and screen readers.
          const Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: CustomPaint(painter: _BackgroundRingsPainter()),
              ),
            ),
          ),
          Column(
            children: [
              // Persistent top bar showing listening state and quick actions.
              TopStatusBar(
                title: 'Listening...',
                onClosePressed: () => Navigator.of(context).maybePop(),
                onAlertPressed:
                    onAlertPressed ??
                    () => _showUnavailableMessage(context, 'Emergency alert'),
              ),
              // Scrollable main content area that still fills available height on tall screens.
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top-right quick input actions (camera and microphone).
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    tooltip: 'Open camera',
                                    color: const Color(0xFFAAAAAA),
                                    iconSize: 34,
                                    onPressed:
                                        onCameraPressed ??
                                        () => _showUnavailableMessage(
                                          context,
                                          'Camera input',
                                        ),
                                    icon: const Icon(Icons.camera_alt),
                                  ),
                                  IconButton(
                                    tooltip: 'Use microphone',
                                    style: conversationContent == null
                                        ? null
                                        : IconButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF454545,
                                            ),
                                            shape:
                                                const RoundedRectangleBorder(),
                                          ),
                                    color: const Color(0xFFAAAAAA),
                                    iconSize: 34,
                                    onPressed:
                                        onMicrophonePressed ??
                                        () => _showUnavailableMessage(
                                          context,
                                          'Voice input',
                                        ),
                                    icon: const Icon(Icons.mic),
                                  ),
                                ],
                              ),
                            ),
                            // Wake-word guidance text.
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                conversationContent == null
                                    ? 'Say key word to start the conversation'
                                    : 'Say key word to Stop the conversation',
                                style: const TextStyle(
                                  color: Color(0xFFE5E5E5),
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            // Main greeting prompt positioned proportionally down the screen.
                            if (conversationContent != null)
                              conversationContent!
                            else
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  24,
                                  constraints.maxHeight * 0.2,
                                  24,
                                  24,
                                ),
                                child: Semantics(
                                  header: true,
                                  child: const Text(
                                    'How can I help you',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom navigation bar respecting the device home indicator inset.
              const SafeArea(
                top: false,
                minimum: EdgeInsets.only(bottom: 12),
                child: Navbar(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Paints subtle translucent circular rings across the dark background.
class _BackgroundRingsPainter extends CustomPainter {
  const _BackgroundRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = const Color(0xFF454545)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Positions are proportional so the pattern follows the phone's size.
    const rings = [
      (x: 0.30, y: 0.33, radius: 0.13),
      (x: 0.96, y: 0.33, radius: 0.13),
      (x: -0.04, y: 0.52, radius: 0.13),
      (x: 0.62, y: 0.65, radius: 0.13),
      (x: 0.25, y: 0.77, radius: 0.13),
      (x: 0.84, y: 0.86, radius: 0.13),
      (x: 0.02, y: 0.98, radius: 0.13),
    ];

    // Clip to bounds so rings extending off-screen do not bleed outside the painter.
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final ring in rings) {
      final center = Offset(size.width * ring.x, size.height * ring.y);
      final radius = size.shortestSide * ring.radius;
      // Soft radial shading gives each ring subtle depth against the dark surface.
      final fill = Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF202020), Color(0xFF171717)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawCircle(center, radius, fill);
      canvas.drawCircle(center, radius, outline);
    }
    canvas.restore();
  }

  // Static pattern never changes across repaints.
  @override
  bool shouldRepaint(covariant _BackgroundRingsPainter oldDelegate) => false;
}
