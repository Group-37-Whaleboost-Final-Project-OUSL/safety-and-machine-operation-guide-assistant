# AI answering routing

`app_router.dart` registers the AI answering, conversation, procedure, and camera destinations.
`lib/main.dart` connects `AppRouter.routes` to `MaterialApp.routes`.
Welcome remains the home screen, and login keeps its existing navigation.

Each AI page owns its `routeName` constant. Register new AI pages in `AppRouter.routes`
and navigate with `Navigator.of(context).pushNamed(Page.routeName)`. Use
`Navigator.pop` or `maybePop` to return to the previous screen.

Keep AI route builders here. Dialogs can continue using Flutter's dialog
navigation APIs.

The shared camera icon pushes `AiCameraPage.routeName` (`/ai-camera`). The page
opens the rear camera and provides a photo review with Retake and Use photo.
Use photo returns `Uint8List` image bytes to the calling assistant page, which
displays a rounded photo-question panel with a thumbnail, Listening placeholder,
and send button. This draft temporarily replaces the conversation content;
removing the photo restores the conversation. Back and Close from the camera
return without changing the draft. Questions can be typed and submitted through
`AiAnsweringPage.onPhotoSubmitted`. Without that callback, sending shows the
unavailable notice and preserves the draft. Photos stay local to this screen
flow; voice transcription and AI image processing are not connected.

Camera access uses the `camera` plugin on Android, iOS, and web. Permission denial
and unavailable cameras show a retry message. Camera resources are released when
the app becomes inactive or the page is closed. Test the live preview and capture
on a physical device; iOS needs an Apple toolchain for a platform build.

After adding the native camera plugin, stop and run the app again. Hot reload
alone does not register new native plugins. If the Android Kotlin compiler reports
`Could not close incremental caches`, retry with incremental compilation disabled
for that run:

```sh
flutter run --android-project-arg=kotlin.incremental=false
```
