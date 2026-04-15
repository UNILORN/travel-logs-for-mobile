# Repository Guidelines

## Project Structure & Module Organization
This repository is a Flutter application. Put app code in `lib/`, starting from `lib/main.dart`. Keep widget and unit tests in `test/`; the current baseline test is `test/widget_test.dart`. Platform-specific runner and packaging files live in `android/`, `ios/`, `linux/`, `macos/`, `windows/`, and `web/`. Project-wide dependencies and metadata are defined in `pubspec.yaml`, and analyzer rules are configured in `analysis_options.yaml`.

## Build, Test, and Development Commands
Run commands from the repository root.

- `flutter pub get`: install or refresh Dart and Flutter dependencies.
- `flutter run`: launch the app on the connected emulator, simulator, or device.
- `flutter analyze`: run static analysis using the `flutter_lints` ruleset.
- `flutter test`: execute automated tests under `test/`.
- `dart format lib test`: format Dart source before opening a PR.
- `flutter build apk` or `flutter build web`: produce release artifacts for a target platform.

## Coding Style & Naming Conventions
Use standard Dart style: 2-space indentation, trailing commas where they improve widget tree formatting, and `UpperCamelCase` for classes/widgets. Use `lowerCamelCase` for methods and variables, and `snake_case.dart` for new file names. Keep widgets small and focused; move reusable UI into dedicated files under `lib/` as the app grows. Follow the lints inherited from `package:flutter_lints/flutter.yaml`, and prefer `const` constructors where possible.

## Testing Guidelines
Use `flutter_test` for widget and unit tests. Name test files with the `_test.dart` suffix and mirror the source area they cover when possible. Add or update tests for any new UI state, navigation flow, or business logic. Run `flutter test` locally before pushing changes.

## Commit & Pull Request Guidelines
The current history starts with `Initial Commit`, so adopt short, imperative commit messages such as `Add trip list screen` or `Refactor app theme setup`. Keep commits focused on one change. Pull requests should include a brief summary, note any testing performed, and attach screenshots or recordings for visible UI changes. Link the related issue or task when one exists.

## Configuration Notes
Do not commit secrets, API keys, or signing material. Register new assets explicitly in `pubspec.yaml`, and verify platform-specific changes on the affected target before merging.
