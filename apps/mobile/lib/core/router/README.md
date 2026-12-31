# AI answering routing

`app_router.dart` registers only the three AI answering destinations.
`lib/main.dart` connects `AppRouter.routes` to `MaterialApp.routes`.
Welcome remains the home screen, and login keeps its existing navigation.

Each AI page owns its `routeName` constant. Register new AI pages in `AppRouter.routes`
and navigate with `Navigator.of(context).pushNamed(Page.routeName)`. Use
`Navigator.pop` or `maybePop` to return to the previous screen.

Keep AI route builders here. Dialogs can continue using Flutter's dialog
navigation APIs.
