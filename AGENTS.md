# Repository Guidelines

## Project Structure & Module Organization
This repository is a Flutter application for mobile travel logs. App code lives in `lib/`, with `lib/main.dart` kept thin and app setup delegated into `lib/src/app/`. Shared app concerns live under `lib/src/core/`, including routing, theme, and localization. Feature code lives under `lib/src/features/`; keep new feature work grouped by feature and split into `data/`, `domain/`, and `presentation/` folders when the feature needs those layers.

Existing feature areas include `ai`, `auth`, `bookshelf`, `itineraries`, `navigation`, `settings`, `source_trips`, and `tracking`. Shared service abstractions live in `lib/src/services/`. Firebase options are generated in `lib/firebase_options.dart`; avoid hand-editing generated configuration unless the Firebase tooling requires it.

Keep widget and unit tests in `test/`; the current baseline test is `test/widget_test.dart`. Platform-specific runner and packaging files live in `android/`, `ios/`, `linux/`, `macos/`, `windows/`, and `web/`. Project-wide dependencies and metadata are defined in `pubspec.yaml`, and analyzer rules are configured in `analysis_options.yaml`.

## Architecture & State Management
Use the established Flutter stack: `flutter_riverpod` for dependency injection and state, `go_router` for navigation, Firebase packages for auth/data/AI integrations, and `shared_preferences` for lightweight local settings. Prefer adding providers in the relevant feature `providers.dart` file or the nearest existing provider module.

Keep domain models and repository contracts independent from Flutter widgets where practical. Put Firestore/Firebase DTOs and implementations in `data/`, pure app models and interfaces in `domain/`, and screens/widgets in `presentation/`. Route changes should be made through `lib/src/core/router.dart` and should preserve the existing bottom navigation behavior in `lib/src/app/presentation/app_bottom_navigation.dart`.

## Build, Test, and Development Commands
Run commands from the repository root.

- `flutter pub get`: install or refresh Dart and Flutter dependencies.
- `flutter run`: launch the app on the connected emulator, simulator, or device.
- `flutter analyze`: run static analysis using the `flutter_lints` ruleset.
- `flutter test`: execute automated tests under `test/`.
- `dart format lib test`: format Dart source before opening a PR.
- `flutter build apk` or `flutter build web`: produce release artifacts for a target platform.

## Coding Style & Naming Conventions
Use standard Dart style: 2-space indentation, trailing commas where they improve widget tree formatting, and `UpperCamelCase` for classes/widgets. Use `lowerCamelCase` for methods and variables, and `snake_case.dart` for new file names. Follow the lints inherited from `package:flutter_lints/flutter.yaml`, and prefer `const` constructors where possible.

Keep widgets small and focused. Move reusable UI into dedicated files near the feature that owns it, or into a shared location only when multiple features genuinely use it. Keep user-facing strings wired through the existing localization layer in `lib/src/core/localization/` rather than scattering hard-coded labels across screens.

## Testing Guidelines
Use `flutter_test` for widget and unit tests. Name test files with the `_test.dart` suffix and mirror the source area they cover when possible. Add or update tests for any new UI state, navigation flow, provider behavior, repository mapping, or business logic. For Firebase-backed code, prefer testing mapping/parsing logic separately from live services unless an integration test is explicitly required.

Run `flutter test` locally before pushing changes. Run `flutter analyze` after non-trivial edits, dependency changes, route updates, or localization changes.

## Commit & Pull Request Guidelines
The current history starts with `Initial Commit`, so adopt short, imperative commit messages such as `Add trip list screen` or `Refactor app theme setup`. Keep commits focused on one change. Pull requests should include a brief summary, note any testing performed, and attach screenshots or recordings for visible UI changes. Link the related issue or task when one exists.

## Configuration Notes
Do not commit secrets, API keys, private signing material, or local environment files. Register new assets explicitly in `pubspec.yaml`, and verify platform-specific changes on the affected target before merging. Keep Firestore rules and indexes in `firestore.rules` and `firestore.indexes.json`; update them alongside data model changes that require new permissions or queries.

## Sample Data
When adding implementation samples, seed data, mock records, demo fixtures, or test records that represent user-facing travel content, write the sample values in Japanese. Keep names, descriptions, itinerary text, place notes, and other visible record fields natural for Japanese users unless a test specifically requires another language.
