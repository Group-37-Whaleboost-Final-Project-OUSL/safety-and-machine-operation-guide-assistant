# App Name

Short description of the app.

## Getting started
This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)
- If you prefer video documentation, consider: https://www.youtube.com/c/flutterdev

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel).

```bash
git clone <repository-url>
cd <project-folder>
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Project structure

The project is feature-first: each feature holds its own data, domain and presentation layers.

```text
lib/
├── main.dart
├── app.dart                      # MaterialApp, theme, router
│
├── core/                         # App-wide, no feature logic
│   ├── config/                   # env, flavors, API base URLs
│   ├── network/                  # Dio client, interceptors
│   ├── storage/                  # secure storage, local DB
│   ├── error/                    # exceptions, failures
│   ├── router/                   # go_router routes, auth guards
│   ├── theme/
│   └── utils/
│
├── shared/                       # Reused by 2+ features
│   ├── widgets/
│   └── models/
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_api.dart             # API calls
│   │   │   ├── user_dto.dart             # JSON mapping
│   │   │   └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── user.dart                 # plain Dart entity
│   │   │   └── auth_repository.dart      # abstract contract
│   │   └── presentation/
│   │       ├── login_screen.dart
│   │       ├── login_controller.dart     # state and UI logic
│   │       └── widgets/
│   └── profile/
│       └── ...
│
└── l10n/                         # translations (.arb)

test/                             # mirrors lib/
integration_test/
assets/
```

## Architecture

```text
Screen → Controller → Repository → API / local DB
```

| Layer | Contains | Must not contain |
|---|---|---|
| `presentation/` | Screens, widgets, controllers | Direct API or database calls |
| `domain/` | Entities, repository contracts | Flutter or Dio imports |
| `data/` | API classes, DTOs, repository implementations | UI code |

### Rules

- Widgets never call APIs directly.
- Features do not import each other's `data/` or `presentation/`.
- Code used by two or more features goes in `shared/`. App-wide infrastructure goes in `core/`.
- Add use-case classes only when logic is complex or reused.

## Main packages

| Need | Package |
|---|---|
| State and dependency injection | `flutter_riverpod` |
| Routing | `go_router` |
| HTTP | `dio` |
| Models | `freezed`, `json_serializable` |
| Token storage | `flutter_secure_storage` |
| Offline database | `drift` |

## Adding a feature

1. Create the folders:

   ```bash
   mkdir -p lib/features/<feature_name>/{data,domain,presentation/widgets}
   ```

2. Define the entity and repository contract in `domain/`.
3. Add the API class, DTO and repository implementation in `data/`.
4. Build the controller and screen in `presentation/`.
5. Register the route in `lib/core/router/`.
6. Add tests under `test/features/<feature_name>/`.

## Naming conventions

| Item | Convention | Example |
|---|---|---|
| Files and folders | `snake_case` | `login_screen.dart` |
| Classes | `PascalCase` | `LoginScreen` |
| Variables and methods | `camelCase` | `fetchUser()` |
| Screens | `*_screen.dart` | `profile_screen.dart` |
| Controllers | `*_controller.dart` | `profile_controller.dart` |
| DTOs | `*_dto.dart` | `user_dto.dart` |

## Common commands

```bash
# Regenerate freezed / json_serializable / drift code
dart run build_runner build --delete-conflicting-outputs

# Format and analyse
dart format .
flutter analyze

# Tests
flutter test
flutter test integration_test

# Release builds
flutter build appbundle --release
flutter build ipa --release
```
