import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/ai_answering/presentation/ai_answering_page.dart';
import 'package:mobile/features/ai_answering/presentation/ai_camera_page.dart';
import 'package:mobile/features/ai_answering/presentation/ai_conversation_page.dart';
import 'package:mobile/features/ai_answering/presentation/ai_procedure_page.dart';
import 'package:mobile/features/ai_answering/presentation/widgets/photo_prompt_composer.dart';
import 'package:mobile/shared/widgets/navbar.dart';

void main() {
  late CameraPlatform originalPlatform;
  late _FakeCameraPlatform camera;

  setUp(() {
    originalPlatform = CameraPlatform.instance;
    camera = _FakeCameraPlatform();
    CameraPlatform.instance = camera;
  });

  tearDown(() => CameraPlatform.instance = originalPlatform);

  for (final page in const [
    AiAnsweringPage(),
    AiConversationPage(),
    AiProcedurePage(),
  ]) {
    testWidgets('camera opens from ${page.runtimeType} and back preserves it', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: page, routes: AppRouter.routes),
      );
      await tester.tap(find.byTooltip('Open camera'));
      await tester.pumpAndSettle();
      expect(find.byType(AiCameraPage), findsOneWidget);
      expect(find.byType(CameraPreview), findsOneWidget);
      expect(find.byType(Navbar).hitTestable(), findsOneWidget);
      expect(camera.selectedCamera?.lensDirection, CameraLensDirection.back);
      expect(camera.audioEnabled, isFalse);

      await tester.tap(find.byTooltip('Back to conversation'));
      await tester.pumpAndSettle();
      expect(find.byType(AiCameraPage), findsNothing);
      expect(find.byType(page.runtimeType), findsOneWidget);
      expect(find.byTooltip('Open camera'), findsOneWidget);
      expect(camera.disposed, hasLength(1));
    });
  }

  testWidgets('capture can be retaken, attached, and removed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: const AiProcedurePage(), routes: AppRouter.routes),
    );
    await tester.tap(find.byTooltip('Open camera'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Take photo'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Captured photo'), findsOneWidget);
    expect(find.text('Use photo'), findsOneWidget);

    await tester.tap(find.text('Retake'));
    await tester.pumpAndSettle();
    expect(find.byType(CameraPreview), findsOneWidget);
    await tester.tap(find.byTooltip('Take photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use photo'));
    await tester.pumpAndSettle();
    expect(find.byType(AiCameraPage), findsNothing);
    expect(find.byType(AiProcedurePage), findsOneWidget);
    expect(find.bySemanticsLabel('Attached machinery photo'), findsOneWidget);
    expect(find.byType(PhotoPromptComposer), findsOneWidget);
    expect(find.text('Listening................'), findsOneWidget);
    expect(find.text('Find the bowl'), findsNothing);
    expect(camera.captures, 2);

    await tester.enterText(find.byType(TextField), 'What is this part?');
    await tester.pump();
    await tester.tap(find.byTooltip('Send photo question'));
    await tester.pumpAndSettle();
    expect(
      find.text('Photo question submission is not connected yet.'),
      findsOneWidget,
    );
    expect(find.text('What is this part?'), findsOneWidget);
    expect(find.bySemanticsLabel('Attached machinery photo'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Remove photo'));
    await tester.tap(find.byTooltip('Remove photo'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Attached machinery photo'), findsNothing);
    expect(find.text('Find the bowl'), findsOneWidget);
  });

  testWidgets('photo question callback receives photo and trimmed text', (
    tester,
  ) async {
    Uint8List? submittedPhoto;
    String? submittedQuestion;
    await tester.pumpWidget(
      MaterialApp(
        home: AiAnsweringPage(
          onPhotoSubmitted: (photo, question) {
            submittedPhoto = photo;
            submittedQuestion = question;
          },
        ),
        routes: AppRouter.routes,
      ),
    );
    await tester.tap(find.byTooltip('Open camera'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Take photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use photo'));
    await tester.pumpAndSettle();
    expect(find.text('How can I help you'), findsNothing);
    expect(find.text('Say key word to Stop the conversation'), findsOneWidget);

    final send = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton && widget.tooltip == 'Send photo question',
    );
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '   ');
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '  Identify this part  ');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(submittedPhoto, orderedEquals(camera.photo));
    expect(submittedQuestion, 'Identify this part');

    // Cancelling a replacement photo keeps the original photo and question.
    await tester.tap(find.byTooltip('Open camera'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back to conversation'));
    await tester.pumpAndSettle();
    expect(find.text('  Identify this part  '), findsOneWidget);
    expect(find.byType(PhotoPromptComposer), findsOneWidget);
  });

  testWidgets('permission denial disables capture and retry opens camera', (
    tester,
  ) async {
    camera.permissionDenied = true;
    await tester.pumpWidget(const MaterialApp(home: AiCameraPage()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Camera access is denied.'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is IconButton && widget.tooltip == 'Take photo',
            ),
          )
          .onPressed,
      isNull,
    );
    camera.permissionDenied = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(CameraPreview), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no camera gives a recoverable message', (tester) async {
    camera.noCamera = true;
    await tester.pumpWidget(const MaterialApp(home: AiCameraPage()));
    await tester.pumpAndSettle();
    expect(find.text('No camera found on this device.'), findsOneWidget);
    camera.noCamera = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(CameraPreview), findsOneWidget);
  });

  testWidgets('failed capture leaves shutter available for retry', (
    tester,
  ) async {
    camera.failCapture = true;
    await tester.pumpWidget(const MaterialApp(home: AiCameraPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Take photo'));
    await tester.pumpAndSettle();
    expect(find.text('Could not take the photo. Try again.'), findsOneWidget);
    camera.failCapture = false;
    await tester.tap(find.byTooltip('Take photo'));
    await tester.pumpAndSettle();
    expect(find.text('Use photo'), findsOneWidget);
  });

  testWidgets('camera is released in background and reopened on resume', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AiCameraPage()));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(camera.disposed, hasLength(1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(camera.created, 2);
    expect(find.byType(CameraPreview), findsOneWidget);
  });

  testWidgets('closing during discovery does not start a camera later', (
    tester,
  ) async {
    final discovery = Completer<List<CameraDescription>>();
    camera.discovery = discovery.future;
    await tester.pumpWidget(
      MaterialApp(home: const AiProcedurePage(), routes: AppRouter.routes),
    );
    await tester.tap(find.byTooltip('Open camera'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Close').hitTestable());
    await tester.pumpAndSettle();
    discovery.complete([_FakeCameraPlatform.rearCamera]);
    await tester.pumpAndSettle();
    expect(camera.created, 0);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(240, 540), Size(360, 800), Size(800, 360)]) {
    testWidgets('photo question fits $size with keyboard and large text', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24, bottom: 24),
              textScaler: TextScaler.linear(2),
            ),
            child: child!,
          ),
          home: const AiAnsweringPage(),
          routes: AppRouter.routes,
        ),
      );
      await tester.tap(find.byTooltip('Open camera'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Take photo'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Use photo'));
      await tester.tap(find.text('Use photo'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoPromptComposer), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byTooltip('Send photo question'));
      expect(
        tester.getRect(find.byTooltip('Send photo question')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(Navbar)).top),
      );

      tester.view.viewInsets = const FakeViewPadding(bottom: 160);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'What part is in this photo?',
      );
      await tester.ensureVisible(find.byTooltip('Send photo question'));
      await tester.pumpAndSettle();
      expect(find.byType(Navbar), findsNothing);
      expect(
        find.byTooltip('Send photo question').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('camera and review fit $size with large text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24, bottom: 24),
              textScaler: TextScaler.linear(2),
            ),
            child: child!,
          ),
          home: const AiCameraPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byTooltip('Take photo')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(Navbar)).top),
      );
      await tester.tap(find.byTooltip('Take photo'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Use photo'));
      await tester.pumpAndSettle();
      expect(find.text('Use photo').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

class _FakeCameraPlatform extends CameraPlatform {
  static const rearCamera = CameraDescription(
    name: 'rear',
    lensDirection: CameraLensDirection.back,
    sensorOrientation: 90,
  );
  static const frontCamera = CameraDescription(
    name: 'front',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 90,
  );

  bool permissionDenied = false;
  bool noCamera = false;
  bool failCapture = false;
  bool? audioEnabled;
  int created = 0;
  int captures = 0;
  final disposed = <int>[];
  CameraDescription? selectedCamera;
  Future<List<CameraDescription>>? discovery;
  final Uint8List photo = File('assets/images/smoga_logo.png')
      .readAsBytesSync();

  @override
  Future<List<CameraDescription>> availableCameras() async =>
      discovery ?? (noCamera ? [] : [frontCamera, rearCamera]);

  @override
  Future<int> createCameraWithSettings(
    CameraDescription cameraDescription,
    MediaSettings mediaSettings,
  ) async {
    if (permissionDenied) throw PlatformException(code: 'CameraAccessDenied');
    selectedCamera = cameraDescription;
    audioEnabled = mediaSettings.enableAudio;
    return ++created;
  }

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {}

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(
        CameraInitializedEvent(
          cameraId,
          1280,
          720,
          ExposureMode.auto,
          true,
          FocusMode.auto,
          true,
        ),
      );

  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      StreamController<CameraErrorEvent>().stream;

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      Stream.value(
        const DeviceOrientationChangedEvent(DeviceOrientation.portraitUp),
      );

  @override
  Widget buildPreview(int cameraId) => const ColoredBox(color: Colors.blueGrey);

  @override
  Future<XFile> takePicture(int cameraId) async {
    if (failCapture) throw PlatformException(code: 'captureFailed');
    captures++;
    return XFile.fromData(photo, mimeType: 'image/png');
  }

  @override
  Future<void> dispose(int cameraId) async => disposed.add(cameraId);
}
