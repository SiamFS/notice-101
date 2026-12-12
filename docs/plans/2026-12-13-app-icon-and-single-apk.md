# Plan: app icon and one APK for every device

**Status:** approved (2026-12-13).
**Branch:** `feat/app-icon-and-single-apk`, from `main`.

## Decisions

| Decision | Reason | Trade-off |
|---|---|---|
| One APK for phones and emulators | With two files, the emulator one was tried on a phone and failed with "App not installed" | 36 MB instead of 18 or 19 |
| Own icon: white megaphone on the primary colour `#0891B2` | The app already uses this megaphone; Flutter's default looks unfinished | Not asked for by the brief, so it is kept to image files |
| Plain, no unread dot | A dot covered the sound waves and was unclear at small sizes | Says less about unread notices |
| Icon files made once, no icon package | One icon doesn't justify a dependency | A new icon means making the files again |
| Adaptive icon on Android 8 and newer, PNG below | The phone picks the shape; Android 13 can tint it | Two versions of one icon |

## 1. Implementation

1. Android: `drawable/ic_launcher_foreground.xml` (vector), `values/ic_launcher_background.xml`, `mipmap-anydpi-v26/ic_launcher.xml`, and the five `mipmap-*/ic_launcher.png`.
2. iOS: every size in `AppIcon.appiconset`, without transparency.
3. `pubspec.yaml`: `1.0.1+2`.
4. README: one download button and link; the "No custom app icon" line goes.
5. Build: `flutter build apk --release --target-platform android-arm64,android-x64 --dart-define=DEBUG_MENU=true`
6. After the merge: rebuild from `main`, test, publish `v1.0.1`.

## 2. Scenarios

| Scenario | Expected |
|---|---|
| Install on a phone or an emulator | The same file installs |
| Launcher, round or square shape | The megaphone is centred and never cut off |
| Android 13 themed icons | A one-colour megaphone |
| App start | The launch screen shows the new icon |

## 3. Edge cases

- **v1.0.0 is already installed:** its split files have higher version codes (Flutter adds 1000 per phone type), so Android sees v1.0.1 as older and refuses it. The README says to uninstall first.
- **Small sizes:** check at 48 px.
- **README links before the release exists:** publish right after the merge.

## 4. Audit

- The brief doesn't mention an icon. No requirement changes.
- No Dart code changes. All tests still run, and the APK is checked on the emulator.

## 5. Optimization

- The foreground is a vector, so one small file covers every screen density on Android 8 and newer.
