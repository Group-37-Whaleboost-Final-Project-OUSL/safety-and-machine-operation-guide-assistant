import 'package:material_ui/material_ui.dart';

/// Decorative background shared by the assistant and camera screens.
class AssistantBackground extends StatelessWidget {
  const AssistantBackground({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: ExcludeSemantics(
      child: CustomPaint(painter: _BackgroundRingsPainter()),
    ),
  );
}

class _BackgroundRingsPainter extends CustomPainter {
  const _BackgroundRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = const Color(0xFF454545)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const rings = [
      (x: 0.30, y: 0.33, radius: 0.13),
      (x: 0.96, y: 0.33, radius: 0.13),
      (x: -0.04, y: 0.52, radius: 0.13),
      (x: 0.62, y: 0.65, radius: 0.13),
      (x: 0.25, y: 0.77, radius: 0.13),
      (x: 0.84, y: 0.86, radius: 0.13),
      (x: 0.02, y: 0.98, radius: 0.13),
    ];

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final ring in rings) {
      final center = Offset(size.width * ring.x, size.height * ring.y);
      final radius = size.shortestSide * ring.radius;
      final fill = Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF202020), Color(0xFF171717)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, fill);
      canvas.drawCircle(center, radius, outline);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BackgroundRingsPainter oldDelegate) => false;
}
