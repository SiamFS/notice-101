# Plan: small downloadable APK and first-time setup steps

**Status:** approved and built (2026-12-13). The release is published after the merge.
**Branch:** `docs/apk-and-setup-guide`, from `main`.
**Goal:** a reviewer without Flutter installs a small file and can still see every state.

## Measured on this project

| Build | Size |
|---|---|
| Debug, 3 phone types (default) | 221 MB |
| Debug, arm64 + x64 | 188 MB on disk; contents are 136 MB |
| Release, arm64 + x64 in one file | 38 MB |
| **Release, phone file (arm64)** | **19 MB** |
| **Release, emulator file (x64)** | **20 MB** |

- The 52 MB gap in the second row is unused space in the file. Likely cause: Gradle updated the earlier APK in place. Not confirmed with a clean build.
- A debug APK also carries the uncompiled Dart code (`kernel_blob.bin`, 31 MB) and a larger Flutter engine.

## Decisions

| Decision | Reason | Trade-off |
|---|---|---|
| Publish a release build | 19 to 20 MB per file, and compiled code runs at full speed | The debug menu is off in release by default |
| Turn the menu on with a build flag, `--dart-define=DEBUG_MENU=true` | The brief asks for a switch that fails the next load or save; reviewers need it in the APK | One constant, and the "debug builds only" rule changes |
| Two files, split by phone type | Each is about half the size; the standard Flutter way | The reviewer picks one, so names and the README say which: `notice-101-phone-arm64.apk`, `notice-101-emulator-x64.apk`. No old 32-bit phones |
| Signed with the debug key | Already set up; not going to the Play Store | Not suitable for a store |
| GitHub Release, not committed to Git | Clones stay small | Publishing is a separate step |

Rejected: a debug APK (188 MB or more), one combined release APK (38 MB), and a release APK without the menu (reviewers could only show failures with airplane mode).

## 1. Implementation

1. `lib/core/debug/debug_switches.dart`: `const kDebugMenuEnabled = kDebugMode || bool.fromEnvironment('DEBUG_MENU');`
2. `lib/features/notices/presentation/widgets/notices_screen.dart`: use it in place of `kDebugMode`.
3. README: "First time with Flutter?" steps, two download links, and the menu's new rule.
4. AGENTS.md, docs/UX_DESIGN.md: the same rule.
5. `flutter clean`, then:
   `flutter build apk --release --split-per-abi --target-platform android-arm64,android-x64 --dart-define=DEBUG_MENU=true`
6. Test the x64 file on the emulator. The arm64 file needs a real phone or an Apple Silicon Mac.
7. After the PR is merged: rebuild from `main`, test again, publish as `v1.0.0` with its SHA-256.

## 2. Scenarios

| Scenario | Expected |
|---|---|
| `flutter run` | Menu opens, as now |
| Release without the flag | No menu |
| Published APK | Menu opens; both switches work once, then Retry works |
| Published APK: restart, airplane mode, Bangla, dark mode | Same as the debug build |
| Reviewer has no Flutter | Downloads the APK and opens it |

## 3. Edge cases

- **Wrong file picked:** Android refuses to install it. The README says phone = arm64, PC emulator = x64, emulator on an Apple Silicon Mac = arm64.
- **Release code shrinking breaks a plugin:** test saving, the offline check and the attachment link in the APK.
- **An older copy with another signature is installed:** install fails; the README says to uninstall it first.
- **32-bit phone or Android below the minimum:** the APK won't install; the README says what is supported.
- **Play Protect warning:** the README says to expect it.
- **Link goes live before the release exists:** publish right after the merge, then open the link.
- **Private data:** scan the APK for personal data before publishing.

## 4. Audit

- Brief: "a small debug switch makes the next load or save fail once". It doesn't say debug builds only; that was our choice.
- Existing tests cover the menu. Release with and without the flag is checked on the emulator, because tests always run in debug mode.
- `flutter analyze`, `dart format`, `flutter test`, build_runner: all clean.
- CI runs in full, because app code changes.

## 5. Optimization

- 221 MB to 19 and 20 MB per file, with two lines of app code and no new package.
- Unused icons are already removed by Flutter in release builds.
