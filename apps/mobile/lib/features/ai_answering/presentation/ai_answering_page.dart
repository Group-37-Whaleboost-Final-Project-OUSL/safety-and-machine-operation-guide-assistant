import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/assistant_background.dart';
import '../../../shared/widgets/navbar.dart';
import '../../../shared/widgets/top_status_bar.dart';
import 'ai_camera_page.dart';
import 'widgets/photo_prompt_composer.dart';

/// Screen displayed while the AI assistant is waiting for a wake word or
/// user prompt via voice or camera input.
class AiAnsweringPage extends StatefulWidget {
  const AiAnsweringPage({
    super.key,
    this.onCameraPressed,
    this.onMicrophonePressed,
    this.onAlertPressed,
    this.onPhotoSubmitted,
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

  /// Handles the attached photo and its question when a service is connected.
  final void Function(Uint8List photo, String question)? onPhotoSubmitted;

  /// Optional conversation view displayed in place of the greeting.
  final Widget? conversationContent;

  @override
  State<AiAnsweringPage> createState() => _AiAnsweringPageState();
}

class _AiAnsweringPageState extends State<AiAnsweringPage> {
  Uint8List? _photo;
  final _contentScrollController = ScrollController();

  @override
  void dispose() {
    _contentScrollController.dispose();
    super.dispose();
  }

  Future<void> _openCamera() async {
    final photo = await Navigator.of(context)
        .pushNamed<Uint8List>(AiCameraPage.routeName);
    if (!mounted || photo == null) return;
    setState(() => _photo = photo);
    if (_contentScrollController.hasClients) {
      _contentScrollController.jumpTo(0);
    }
  }

  void _submitPhotoQuestion(Uint8List photo, String question) {
    final onSubmit = widget.onPhotoSubmitted;
    if (onSubmit != null) {
      onSubmit(photo, question);
    } else {
      _showUnavailableMessage(context, 'Photo question submission');
    }
  }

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
          const Positioned.fill(child: AssistantBackground()),
          Column(
            children: [
              // Persistent top bar showing listening state and quick actions.
              TopStatusBar(
                title: 'Listening...',
                onClosePressed: () => Navigator.of(context).maybePop(),
                onAlertPressed:
                    widget.onAlertPressed ??
                    () => _showUnavailableMessage(context, 'Emergency alert'),
              ),
              // Scrollable main content area that still fills available height on tall screens.
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      controller: _contentScrollController,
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
                                        widget.onCameraPressed ?? _openCamera,
                                    icon: const Icon(Icons.camera_alt),
                                  ),
                                  IconButton(
                                    tooltip: 'Use microphone',
                                    style:
                                        widget.conversationContent == null &&
                                            _photo == null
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
                                        widget.onMicrophonePressed ??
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
                                widget.conversationContent == null &&
                                        _photo == null
                                    ? 'Say key word to start the conversation'
                                    : 'Say key word to Stop the conversation',
                                style: const TextStyle(
                                  color: Color(0xFFE5E5E5),
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            if (_photo case final photo?)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  24,
                                  16,
                                  24,
                                ),
                                child: PhotoPromptComposer(
                                  key: ObjectKey(photo),
                                  photo: photo,
                                  onRemove: () => setState(() => _photo = null),
                                  onSubmit: (question) =>
                                      _submitPhotoQuestion(photo, question),
                                ),
                              )
                            // Main greeting prompt positioned proportionally down the screen.
                            else if (widget.conversationContent != null)
                              widget.conversationContent!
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
              if (MediaQuery.viewInsetsOf(context).bottom == 0)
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
