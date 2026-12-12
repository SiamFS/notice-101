# Notice 101

A single-screen notice board for students, built with Flutter. Unread notices stand out, tapping a notice expands it in place and marks it read straight away, and a failed save rolls back with a Retry option.

> Work in progress. Full documentation (key decisions, screenshots, AI prompt log) is added when the features are complete.

## Requirements

- Flutter **3.50.2** (stable), Dart 3.14
- Android SDK with NDK 28.2, or Xcode for iOS

## Run

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so `build_runner` is only needed after changing annotated code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Checks

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

CI runs these checks on pull requests into `main` and on pushes to `main`. It also checks that the generated files are up to date and builds a debug Android APK.
