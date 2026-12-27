import 'package:material_ui/material_ui.dart';

class TopStatusBar extends StatelessWidget implements PreferredSizeWidget {
  const TopStatusBar({
    super.key,
    required this.title,
    this.onClosePressed,
    this.onAlertPressed,
    this.onLogoPressed,
    this.showAlertButton = true,
  });

  final String title;
  final VoidCallback? onClosePressed;
  final VoidCallback? onAlertPressed;
  final VoidCallback? onLogoPressed;
  final bool showAlertButton;

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1A1A1A),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onLogoPressed,
                  child: Image.asset(
                    'assets/images/smoga_logo.png',
                    width: 72,
                    height: 68,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (showAlertButton)
                  IconButton(
                    tooltip: 'Emergency alert',
                    onPressed: onAlertPressed,
                    icon: const Icon(Icons.report_outlined, color: Colors.red),
                  ),
                if (onClosePressed != null)
                  IconButton(
                    tooltip: 'Close',
                    onPressed: onClosePressed,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
