import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable top status bar used across SMOGA mobile screens.
///
/// Displays the SMOGA brand logo on the left, a single-line title that
/// truncates with an ellipsis when space is constrained, an optional circular
/// close button (shown when [onClosePressed] is provided), and a red octagon
/// alert button on the right.
///
/// Can be passed directly to [Scaffold.appBar] or placed at the top of a
/// [Column].
class TopStatusBar extends StatelessWidget implements PreferredSizeWidget {
  const TopStatusBar({
    super.key,
    required this.title,
    this.onAlertPressed,
    this.onClosePressed,
    this.onLogoPressed,
    this.showAlertButton = true,
    this.logoAssetPath = defaultLogoAssetPath,
    this.backgroundColor = defaultBackgroundColor,
    this.height = defaultHeight,
    this.alertTooltip = 'Emergency alert',
    this.closeTooltip = 'Close',
  });

  /// Default asset path for the SMOGA logo.
  static const String defaultLogoAssetPath = 'assets/images/smoga_logo.png';

  /// Default dark charcoal bar background color matching the design.
  static const Color defaultBackgroundColor = Color(0xFF141414);

  /// Default content height of the status bar (excluding system top inset).
  static const double defaultHeight = 80.0;

  /// Title text shown beside the logo (e.g. "Hello John Doe", "Listening...").
  final String title;

  /// Called when the red octagon alert button is tapped.
  final VoidCallback? onAlertPressed;

  /// Called when the circular close ("X") button is tapped.
  ///
  /// The close button is rendered only when this callback is non-null.
  final VoidCallback? onClosePressed;

  /// Called when the SMOGA logo is tapped.
  final VoidCallback? onLogoPressed;

  /// Whether to display the red octagon alert button on the right.
  final bool showAlertButton;

  /// Asset path for the logo rendered on the left.
  final String logoAssetPath;

  /// Background color of the bar (extends behind the system status bar).
  final Color backgroundColor;

  /// Content height of the bar, excluding safe-area top padding.
  final double height;

  /// Accessibility label / tooltip for the alert button.
  final String alertTooltip;

  /// Accessibility label / tooltip for the close button.
  final String closeTooltip;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      logoAssetPath,
      height: height * 0.78,
      fit: BoxFit.contain,
      semanticLabel: 'SMOGA Marine Engine AI Assistant',
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Material(
        color: backgroundColor,
        child: ClipRect(
          child: CustomPaint(
            painter: _StatusBarRingsPainter(
              ringColor: Colors.white.withValues(alpha: 0.22),
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: height,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      if (onLogoPressed != null)
                        InkWell(
                          onTap: onLogoPressed,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: logo,
                          ),
                        )
                      else
                        logo,
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (onClosePressed != null) ...[
                        const SizedBox(width: 8),
                        _CloseCircleButton(
                          tooltip: closeTooltip,
                          onPressed: onClosePressed!,
                        ),
                      ],
                      if (showAlertButton) ...[
                        const SizedBox(width: 4),
                        _AlertOctagonButton(
                          tooltip: alertTooltip,
                          onPressed: onAlertPressed,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseCircleButton extends StatelessWidget {
  const _CloseCircleButton({
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkResponse(
          onTap: onPressed,
          radius: 24,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.8),
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertOctagonButton extends StatelessWidget {
  const _AlertOctagonButton({
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback? onPressed;

  static const Color _alertRed = Color(0xFFEB1111);

  @override
  Widget build(BuildContext context) {
    const icon = CustomPaint(
      size: Size.square(24),
      painter: _EmergencyOctagonPainter(color: _alertRed),
    );

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: onPressed != null,
        label: tooltip,
        child: InkResponse(
          onTap: onPressed,
          radius: 24,
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}

class _StatusBarRingsPainter extends CustomPainter {
  const _StatusBarRingsPainter({required this.ringColor});

  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Subtle decorative ring behind the logo, clipped by the bottom edge.
    final leftRadius = size.height * 0.44;
    canvas.drawCircle(
      Offset(leftRadius + 16, size.height - leftRadius * 0.12),
      leftRadius,
      paint,
    );

    // Subtle decorative ring near the top-right corner.
    final rightRadius = size.height * 0.54;
    canvas.drawCircle(
      Offset(size.width - rightRadius * 0.52, rightRadius * 0.34),
      rightRadius,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _StatusBarRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}

class _EmergencyOctagonPainter extends CustomPainter {
  const _EmergencyOctagonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final inset = strokePaint.strokeWidth / 2;
    final cut = (math.min(w, h) - inset * 2) * 0.29;

    final path = Path()
      ..moveTo(inset + cut, inset)
      ..lineTo(w - inset - cut, inset)
      ..lineTo(w - inset, inset + cut)
      ..lineTo(w - inset, h - inset - cut)
      ..lineTo(w - inset - cut, h - inset)
      ..lineTo(inset + cut, h - inset)
      ..lineTo(inset, h - inset - cut)
      ..lineTo(inset, inset + cut)
      ..close();

    canvas.drawPath(path, strokePaint);

    // Exclamation mark stem
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cx = w / 2;
    final stemRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.43),
        width: 2.0,
        height: h * 0.28,
      ),
      const Radius.circular(1.0),
    );
    canvas.drawRRect(stemRect, fillPaint);

    // Exclamation mark dot
    canvas.drawCircle(Offset(cx, h * 0.67), 1.35, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _EmergencyOctagonPainter oldDelegate) =>
      oldDelegate.color != color;
}

