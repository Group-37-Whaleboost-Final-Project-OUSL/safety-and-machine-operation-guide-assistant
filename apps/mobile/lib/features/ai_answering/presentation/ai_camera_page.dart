import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/assistant_background.dart';
import '../../../shared/widgets/navbar.dart';
import '../../../shared/widgets/top_status_bar.dart';

/// Camera input for the current conversation. Returns the accepted photo bytes.
class AiCameraPage extends StatefulWidget {
  const AiCameraPage({super.key});

  static const routeName = '/ai-camera';

  @override
  State<AiCameraPage> createState() => _AiCameraPageState();
}

class _AiCameraPageState extends State<AiCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Uint8List? _photo;
  String? _error;
  bool _capturing = false;
  int _session = 0;
  Future<void> _release = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_startCamera());
  }

  Future<void> _stopCamera() {
    final controller = _controller;
    _controller = null;
    _session++;
    if (controller != null) _release = controller.dispose();
    return _release;
  }

  Future<void> _startCamera() async {
    final session = ++_session;
    setState(() => _error = null);
    try {
      await _release;
      final cameras = await availableCameras();
      if (!mounted || session != _session) return;
      if (cameras.isEmpty) {
        setState(() => _error = 'No camera found on this device.');
        return;
      }
      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      _controller = controller;
      await controller.initialize();
      if (!mounted || session != _session) return;
      setState(() {});
    } on CameraException catch (error) {
      if (!mounted || session != _session) return;
      final release = _stopCamera();
      final failedSession = _session;
      await release;
      if (!mounted || failedSession != _session) return;
      setState(() {
        _error = switch (error.code) {
          'CameraAccessDenied' || 'CameraAccessDeniedWithoutPrompt' =>
            'Camera access is denied. Allow camera access in your device '
                'settings, then try again.',
          'CameraAccessRestricted' =>
            'Camera access is restricted on this device.',
          _ => 'Unable to open the camera. Please try again.',
        };
      });
    } on MissingPluginException {
      _showUnsupportedCamera(session);
    } on UnsupportedError {
      _showUnsupportedCamera(session);
    }
  }

  void _showUnsupportedCamera(int session) {
    if (!mounted || session != _session) return;
    setState(() => _error = 'Camera is not available on this platform.');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Permission prompts can temporarily deactivate the app during initialize.
    if (state == AppLifecycleState.inactive &&
            _controller?.value.isInitialized == true ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_stopCamera());
      setState(() {});
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      unawaited(_startCamera());
    }
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    final session = _session;
    setState(() => _capturing = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted || session != _session) return;
      setState(() => _photo = bytes);
    } catch (_) {
      if (!mounted || session != _session) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not take the photo. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_stopCamera());
    super.dispose();
  }

  Widget _buildPreview() {
    if (_photo case final photo?) {
      return Image.memory(
        photo,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: 'Captured photo',
      );
    }
    if (_error case final error?) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: Color(0xFFAAAAAA),
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _startCamera,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
          semanticsLabel: 'Opening camera',
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ValueListenableBuilder<CameraValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            final orientation = value.deviceOrientation;
            final landscape =
                orientation == DeviceOrientation.landscapeLeft ||
                orientation == DeviceOrientation.landscapeRight;
            final preview = value.previewSize!;
            return FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: landscape ? preview.width : preview.height,
                height: landscape ? preview.height : preview.width,
                child: CameraPreview(controller),
              ),
            );
          },
        ),
        const IgnorePointer(
          child: ExcludeSemantics(
            child: CustomPaint(painter: _CameraFramePainter()),
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    if (_photo != null) {
      return Center(
        child: SingleChildScrollView(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              TextButton(
                onPressed: () => setState(() => _photo = null),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Retake'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_photo),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5D8EAE),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Use photo'),
              ),
            ],
          ),
        ),
      );
    }
    final ready = _controller?.value.isInitialized == true && !_capturing;
    return Center(
      child: IconButton(
        tooltip: 'Take photo',
        onPressed: ready ? _takePhoto : null,
        padding: const EdgeInsets.all(8),
        icon: SizedBox.square(
          dimension: 64,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ready ? const Color(0xFFD9D9D9) : const Color(0xFF777777),
              shape: BoxShape.circle,
            ),
            child: _capturing
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                      semanticsLabel: 'Taking photo',
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TopStatusBar.defaultBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: AssistantBackground()),
          Column(
            children: [
              TopStatusBar(
                title: 'Listening...',
                onClosePressed: () => Navigator.of(context).maybePop(),
                onAlertPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(
                      const SnackBar(
                        content: Text('Emergency alert is not connected yet.'),
                      ),
                    ),
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: IconButton(
                            tooltip: 'Back to conversation',
                            color: Colors.white,
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 22,
                            ),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final preview = ColoredBox(
                              color: Colors.black,
                              child: ClipRect(child: _buildPreview()),
                            );
                            if (constraints.maxHeight < 280 &&
                                constraints.maxWidth > constraints.maxHeight) {
                              return Row(
                                children: [
                                  Expanded(child: preview),
                                  SizedBox(
                                    width: (constraints.maxWidth * 0.35).clamp(
                                      140.0,
                                      240.0,
                                    ),
                                    child: _buildControls(),
                                  ),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                Expanded(child: preview),
                                SizedBox(height: 112, child: _buildControls()),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SafeArea(
                top: false,
                minimum: EdgeInsets.only(bottom: 12, top: 8),
                child: Navbar(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CameraFramePainter extends CustomPainter {
  const _CameraFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.09,
      size.width * 0.84,
      size.height * 0.82,
    );
    final length = size.shortestSide * 0.22;
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (final corner in [
      (point: frame.topLeft, dx: 1, dy: 1),
      (point: frame.topRight, dx: -1, dy: 1),
      (point: frame.bottomLeft, dx: 1, dy: -1),
      (point: frame.bottomRight, dx: -1, dy: -1),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.point.dx, corner.point.dy + length * corner.dy)
          ..lineTo(corner.point.dx, corner.point.dy)
          ..lineTo(corner.point.dx + length * corner.dx, corner.point.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CameraFramePainter oldDelegate) => false;
}
