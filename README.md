# Notice 101

A single-screen notice board for students, built with Flutter. Unread notices stand out and read ones fade back. Tapping a notice opens it in place and marks it read straight away. If the save fails, the notice goes back to unread and a snackbar offers Retry.

[![CI](https://github.com/SiamFS/notice-101/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/SiamFS/notice-101/actions/workflows/ci.yml)
[![Flutter 3.50.2](https://img.shields.io/badge/Flutter-3.50.2-0891B2?logo=flutter&logoColor=white)](https://docs.flutter.dev/)
[![Riverpod 3](https://img.shields.io/badge/Riverpod-3-0891B2)](https://riverpod.dev/)

[![Watch the demo](https://img.shields.io/badge/Watch_the_demo-E5484D?style=for-the-badge&logo=youtube&logoColor=white)](https://youtu.be/0IeLvTqkVfY)
[![Run it](https://img.shields.io/badge/Run_it-0891B2?style=for-the-badge)](#run-it)
[![Screenshots](https://img.shields.io/badge/Screenshots-0F2530?style=for-the-badge)](#screenshots)
[![Key decisions](https://img.shields.io/badge/Key_decisions-0F2530?style=for-the-badge)](#key-decisions)
[![Architecture](https://img.shields.io/badge/Architecture-0F2530?style=for-the-badge)](docs/ARCHITECTURE.md)
[![Plans](https://img.shields.io/badge/Plans-0F2530?style=for-the-badge)](docs/plans/README.md)
[![AI prompt log](https://img.shields.io/badge/AI_prompt_log-0F2530?style=for-the-badge)](docs/ai/AI_PROMPTS.md)

### Demo video

https://github.com/user-attachments/assets/977a5b33-5374-44d5-8c83-6f54c2edb285

Press play above, or **[watch it on YouTube](https://youtu.be/0IeLvTqkVfY)**. It shows loading, empty and error states, a failed save with Retry, both debug switches, filters, swipe, an attachment, dark mode and Bangla.

**Please note: parts of this video are sped up to show the features in a short time.**

### Download

| File | Works on | Size |
|---|---|---:|
| **[notice-101.apk](https://github.com/SiamFS/notice-101/releases/latest/download/notice-101.apk)** (recommended) | Phones and emulators | 36 MB |
| [notice-101-phone-arm64.apk](https://github.com/SiamFS/notice-101/releases/latest/download/notice-101-phone-arm64.apk) | Android phones only | 18 MB |
| [notice-101-emulator-x64.apk](https://github.com/SiamFS/notice-101/releases/latest/download/notice-101-emulator-x64.apk) | Emulators on Windows, Linux and Intel Macs only | 19 MB |

Not sure? Take the first one. [How to install it](#run-it), or see [all releases](https://github.com/SiamFS/notice-101/releases).

### Screenshots

All taken on one emulator (Pixel 7, Android 16). Click a picture to see it full size.

**To open the debug switches, long-press the "Notices" title at the top of the app. Then turn on "Fail next load" or "Fail next save".**

| Notices | Opened in place | Save failed, with Retry |
|:---:|:---:|:---:|
| <a href="docs/screenshots/01-list.png"><img src="docs/screenshots/01-list.png" width="240" alt="Notice list with five unread notices in bold, each labelled New" title="Click to see it full size"></a> | <a href="docs/screenshots/02-opened.png"><img src="docs/screenshots/02-opened.png" width="240" alt="First notice opened in place, its New label gone and the unread count down to four" title="Click to see it full size"></a> | <a href="docs/screenshots/03-save-failed.png"><img src="docs/screenshots/03-save-failed.png" width="240" alt="A notice back to unread, with a snackbar saying Couldn't mark as read and a Retry button" title="Click to see it full size"></a> |

| Loading | Empty | Error, with Retry | All caught up | Debug switches |
|:---:|:---:|:---:|:---:|:---:|
| <a href="docs/screenshots/04-loading.png"><img src="docs/screenshots/04-loading.png" width="150" alt="Title and five grey skeleton rows" title="Click to see it full size"></a> | <a href="docs/screenshots/05-empty.png"><img src="docs/screenshots/05-empty.png" width="150" alt="Megaphone icon with the text No notices yet" title="Click to see it full size"></a> | <a href="docs/screenshots/06-error.png"><img src="docs/screenshots/06-error.png" width="150" alt="Warning icon, Couldn't load notices, and a Retry button" title="Click to see it full size"></a> | <a href="docs/screenshots/07-caught-up.png"><img src="docs/screenshots/07-caught-up.png" width="150" alt="Unread chip selected, with the text You're all caught up" title="Click to see it full size"></a> | <a href="docs/screenshots/14-debug-switches.png"><img src="docs/screenshots/14-debug-switches.png" width="150" alt="The debug panel with Fail next load off and Fail next save on" title="Click to see it full size"></a> |

| Swipe | Undo | Attachment | Dark mode | Bangla |
|:---:|:---:|:---:|:---:|:---:|
| <a href="docs/screenshots/11-swipe.png"><img src="docs/screenshots/11-swipe.png" width="150" alt="A notice swiped to the right, with Mark as read showing behind it" title="Click to see it full size"></a> | <a href="docs/screenshots/12-undo.png"><img src="docs/screenshots/12-undo.png" width="150" alt="The swiped notice now read, with a snackbar saying Marked as read and an Undo button" title="Click to see it full size"></a> | <a href="docs/screenshots/13-attachment.png"><img src="docs/screenshots/13-attachment.png" width="150" alt="The exam routine PDF open in a panel over the app" title="Click to see it full size"></a> | <a href="docs/screenshots/08-dark.png"><img src="docs/screenshots/08-dark.png" width="150" alt="The notice list in dark mode" title="Click to see it full size"></a> | <a href="docs/screenshots/09-bangla.png"><img src="docs/screenshots/09-bangla.png" width="150" alt="The notice list in Bangla, with Bangla digits" title="Click to see it full size"></a> |

## Contents

- [Screenshots](#screenshots)
- [Requirements checklist](#requirements-checklist)
- [Run it](#run-it)
- [How to see every state](#how-to-see-every-state)
- [Architecture](#architecture)
- [Key decisions](#key-decisions)
- [Testing and CI](#testing-and-ci)
- [What I cut](#what-i-cut)
- [What I'd do with more time](#what-id-do-with-more-time)
- [How I used AI](#how-i-used-ai)
- [Documentation](#documentation)

## Requirements checklist

What the brief asks of the app, and where to check it.

| Requirement | Where to look |
|---|---|
| **Must have** | |
| Notices come through a repository from a mock API, after 5 s | [Mock adapter](lib/features/notices/data/mock/mock_notices_adapter.dart), [repository](lib/features/notices/data/repositories/notices_repository_remote.dart) |
| All and Unread chips, unread count, pull to refresh | [Screen tests](test/features/notices/presentation/widgets/notices_screen_test.dart) |
| Tapping opens a notice in place and marks it read at once | [Card tests](test/features/notices/presentation/widgets/notice_card_test.dart), [view model](lib/features/notices/presentation/view_models/notice_read_view_model.dart) |
| Mark all read | [View model tests](test/features/notices/presentation/view_models/notice_read_view_model_test.dart) |
| A failed save rolls back, with Retry | Same tests, and the [device flow](integration_test/read_flow_test.dart) |
| Double taps send one request | [View model tests](test/features/notices/presentation/view_models/notice_read_view_model_test.dart) |
| Read state survives a restart | [Wiring tests](test/config/dependencies_test.dart), and the [device flow](integration_test/read_flow_test.dart) |
| **States** | |
| Loading, empty and error, plus "You're all caught up" | [Screenshots](#screenshots), [screen tests](test/features/notices/presentation/widgets/notices_screen_test.dart) |
| **Stack and rules** | |
| Riverpod codegen, go_router, Dio, freezed | [`pubspec.yaml`](pubspec.yaml) |
| Screens never import the data layer | [Architecture test](test/architecture_test.dart) |
| English and Bangla, no hard-coded text | [Translations](assets/translations), [key check](test/translations_test.dart) |
| Colours and spacing from the theme, light and dark | [Theme](lib/core/theme) |
| 12 notices, and a switch that fails the next load or save once | [Mock data](assets/mock/notices.json), [debug switches](lib/core/debug/debug_switches.dart) |
| **Bonus** | |
| Category chips | [Filter](lib/features/notices/presentation/view_models/notice_filter_view_model.dart) |
| Swipe to mark read or unread, with Undo | [View model](lib/features/notices/presentation/view_models/notice_read_view_model.dart) |
| Attachment chip | [Chip](lib/features/notices/presentation/widgets/attachment_chip.dart) |

## Run it

### Without Flutter: install the APK

Get `notice-101.apk` from [Download](#download) at the top of this page, then:

- **Phone:** open the file, and allow the install if Android asks.
- **Emulator:** drag the file onto its window.

It needs Android 7 or newer and doesn't run on old 32-bit phones. Android may warn about the app because it isn't from the Play Store. If the install fails and you already have a copy of the app, uninstall that one first.

This is a release build with the debug menu left on, so you can show a failed load or save. Only the empty state needs a code change.

### With Flutter

You need Flutter **3.50.2** (stable, Dart 3.14) and an Android emulator or phone (Android SDK with NDK 28.2).

```bash
flutter pub get
flutter run
```

**First time with Flutter?** Install [Flutter](https://docs.flutter.dev/install) and [Android Studio](https://developer.android.com/studio), which brings the Android SDK and an emulator. Then run:

```bash
flutter doctor                      # lists what is still missing
flutter doctor --android-licenses   # accepts the Android licences
```

`flutter pub get` downloads every library in the right version, so there is nothing else to set up.

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the app runs without code generation. After changing a `@riverpod`, `@freezed` or JSON model file, regenerate them:

```bash
dart run build_runner build --delete-conflicting-outputs
```

The iOS project is included, but I haven't built or run it.

## How to see every state

Every call to the mock API takes **5 seconds**, so loading and saving are easy to see.

| State | How to see it |
|---|---|
| Loading | Start the app. The title and five skeleton rows show for 5 s. |
| Opened and marked read | Tap an unread notice. "New" disappears and the unread count drops at once. |
| Save failed | Long-press the "Notices" title, turn on **Fail next save**, then open an unread notice. After 5 s it goes back to unread and the snackbar shows **RETRY**. |
| Mark all read failed | Same switch, then tap **Mark all read**. Every notice it changed goes back to unread. |
| Error | Turn on airplane mode and pull to refresh, or start the app offline. **Retry** recovers once you are back online. **Fail next load** in the debug sheet does the same without going offline. |
| Empty | In [`mock_notices_adapter.dart`](lib/features/notices/data/mock/mock_notices_adapter.dart), find `EMPTY-STATE TOGGLE`, comment out the line below it, uncomment the next one, then hot restart. |
| All caught up | Tap **Mark all read**, then the **Unread** chip. |
| Swipe and Undo | Swipe a notice left or right. It flips between read and unread, and after the save a snackbar offers **UNDO**. |
| Attachment | "Exam routine published" has one. Tap the chip to open a sample PDF over the app, and **✕** to come back. The notice is now read. It needs a connection. |
| Bangla | Tap **বাং** in the app bar. **EN** switches back. |
| Dark mode | Switch the phone to dark mode. |
| Read state after a restart | Open a notice, wait for the save, close the app fully and start it again. |

## Architecture

```mermaid
flowchart LR
    P[presentation<br/>screen, widgets, view models] --> D[domain<br/>models, NoticesRepository, Failure]
    DA[data<br/>mock API, Dio client, storage, repository] --> D
    C[config/dependencies.dart] -. connects .-> DA
```

The app follows Flutter's [architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations). `presentation` never imports `data`, and only `config/dependencies.dart` knows about both. A [test](test/architecture_test.dart) fails CI if that changes.

How a tap becomes a saved read, or a rollback:

```mermaid
sequenceDiagram
    actor S as Student
    participant C as NoticeCard
    participant VM as NoticeReadViewModel
    participant R as NoticesRepository
    S->>C: tap
    C->>VM: openOrClose(id)
    VM-->>C: open, shown read at once, count drops
    VM->>R: markRead(id)
    alt saved
        R-->>VM: ok, id saved on the phone
    else failed
        R-->>VM: Failure
        VM-->>C: back to unread, card closes
        VM-->>S: snackbar "Couldn't mark as read" with RETRY
    end
```

The folder map, mock API contract and state details are in the [architecture guide](docs/ARCHITECTURE.md).

## Key decisions

Each one: what I decided, why, and what it costs.

**The mock API waits 5 seconds.**\
The brief asks for 5 s in two places and "about half a second" in one. I went with 5 s, as one constant (`kMockDelay`), because it makes the skeleton and the optimistic update easy to see.\
*Trade-off:* the app feels slow on purpose. Tests inject their own short delay.

**The mock lives inside Dio, as an `HttpClientAdapter`.**\
The app's real network code runs unchanged: Dio, error mapping and JSON parsing. A real backend would only drop one override in `config/dependencies.dart`.\
*Trade-off:* a little more code than returning a hard-coded list.

**Read changes live in their own view model, `NoticeReadViewModel`.**\
Pull to refresh rebuilds the feed's view model, and Riverpod 3 throws when a rebuilt provider's `Ref` is used. A save in progress would then lose its rollback. This view model is never rebuilt, and a rollback restores only the notices that save changed. I wrote it by hand because Riverpod's Mutations API is still experimental.\
*Trade-off:* one more view model, and the list joins two sources.

**Read state is saved on the phone only after the server confirms.**\
A failed save leaves nothing behind to undo. On startup the mock server loads the same saved state, so the two agree after a restart.\
*Trade-off:* closing the app during a save loses that read.

**Failures are never random, and retrying is the student's choice.**\
They come only from the debug switches and from having no connection, so every error can be shown on demand. Riverpod 3 also retries failed providers by itself, which would hide the error view, so I turned that off.\
*Trade-off:* the offline check looks at the phone's connection, not a real socket error.

**Filtering happens on the phone.**\
The list is already loaded, so switching chips is instant instead of another 5 s wait. The mock still serves `GET /notices?filter=unread`, as the brief lists it.\
*Trade-off:* thousands of notices would need filtering and paging on the server.

<details>
<summary><b>More decisions: data, design, swipe and packages</b></summary>

<br>

**`published_at` is a full date and time, and ages are measured against `server_time`.**\
The brief's example has a time only, which can't give "Yesterday" or a weekday. The demo data has a fixed `server_time` (10 Dec 2026, 12:00 in Dhaka), so the times read the same on any day.\
*Trade-off:* "2 h ago" describes the demo's frozen clock, not the real one.

**A failed load shows the error view, even over an older list.**\
Going offline and pulling to refresh then always ends in the same state, with Retry.\
*Trade-off:* the student loses sight of loaded notices until Retry works.

**The domain throws `Failure` instead of returning a `Result` type.**\
Flutter's Compass sample returns `Result`. Riverpod's `AsyncValue` already captures errors, so that would mean doing it twice.\
*Trade-off:* the compiler doesn't force callers to handle failures.

**Unread never relies on colour alone.**\
An unread notice has a bold title, a "New" label and full opacity. Screen readers hear "Unread".

**The language button shows the language it switches to.**\
The wireframe has no language button, but the brief requires Bangla, and one tap lets you check it. It says "বাং" in English and "EN" in Bangla. Short labels leave room for "Mark all read" on a small phone, and screen readers hear the full phrase.

**The unread count sits on the Unread chip only.**\
The brief asks for one badge, and the wireframe shows none beside the title.

**RETRY in the snackbar is amber.**\
The wireframe draws it amber, which isn't one of the four brand colours, so it has its own theme colour.

**The debug switches have no visible button.**\
A long press on the title opens them, so they never show in screenshots. They exist in debug builds, and in the downloadable APK through `--dart-define=DEBUG_MENU=true`. A normal release build doesn't have them.

**Undo appears after the save, not at the swipe.**\
An Undo offered at once would race the save it is undoing.\
*Trade-off:* it shows about 5 s after the swipe.

**Mark unread is a real save.**\
Seven of the twelve notices start read. Without saving "unread", a swiped notice would come back read after a restart. So the mock has one extra call, `POST /notices/{id}/unread`.

**Only http and https links become an attachment chip.**\
Other links are dropped in the data layer, so a chip can only open a web page.

**Packages I chose myself** (the brief names the others): `shared_preferences` for local storage, `connectivity_plus` for the offline check, `intl` for Bangla digits and `url_launcher` for attachments. There is no UI kit.

</details>

## Testing and CI

**271 unit and widget tests** run on every pull request that touches the app, along with a formatting check, the analyzer, a check that generated files are up to date, and a debug Android build. Pull requests that change only docs skip these. `main` only accepts pull requests with both CI jobs passed or skipped.

[![All checks passed on pull request 10: android-build, changes, check and GitGuardian](docs/screenshots/10-ci-passed.png)](https://github.com/SiamFS/notice-101/actions/runs/48990256259)

*Checks on pull request #10. Click for that run, or see [all runs](https://github.com/SiamFS/notice-101/actions/workflows/ci.yml).*

Run the same checks yourself:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Three more flows run on an emulator or phone, with real storage. They are not part of CI:

```bash
flutter test integration_test
```

- **What I focused on:** the optimistic saves. The tests cover rollback, double taps, a refresh during a save, and a failed "Mark all read" restoring only what it changed.
- **Layout:** tests check for overflow on a small phone at double text size.
- **No real waits in unit and widget tests:** the mock delay is injected, and widget tests move time forward themselves.
- **Fakes are hand-written** ([`testing/`](testing)), with no mocking package.
- **Checked on an emulator, outside the test suite:** airplane mode and Retry after reconnecting, dark mode, Bangla, and a full restart.

## What I cut

- **No real backend, accounts or paging.** The brief asks for a mock.
- **No offline copy of the notices.** Only read state is stored.
- **No golden tests**, because they break across fonts and operating systems.

Known limits:

- Two failures close together show only the latest snackbar. The other notice is already back to unread and can be opened again.
- RETRY on a failed "Mark all read" does nothing while a single save is still running.
- Opening a card while its own "unread" save is running opens it but leaves it unread.

## What I'd do with more time

- Keep the last loaded list, so offline shows old notices with a banner instead of the error view.
- Queue saves made offline and send them when the connection returns.
- Add paging and server-side filtering for long lists.
- Run the integration tests in CI on an Android emulator.
- Queue saves per notice, so Undo could appear at the moment of the swipe.

<details>
<summary><b>How this would scale past one feature</b></summary>

<br>

One app with feature folders fits one feature. It matches Flutter's [Compass app](https://docs.flutter.dev/app-architecture/case-study) and Code With Andrea's [feature-first layout](https://codewithandrea.com/articles/flutter-project-structure/).

Past about three features, or once several apps share code, I would move to one package per feature in a Dart pub workspace, with `core` as a shared package. The compiler would then enforce the rules that `architecture_test.dart` checks today.

</details>

## How I used AI

I built this with Claude Code in VS Code and the [Superpowers](https://github.com/obra/superpowers) plugin. The brief allows AI tools.

- **Rules first.** [`AGENTS.md`](AGENTS.md) holds the rules the AI worked under: the brief's requirements, the architecture rules and the definition of done.
- **Plan before code.** For each feature branch, the AI wrote a plan with scenarios and edge cases, and I approved it before any code was written. The plans are in [`docs/plans/`](docs/plans/README.md).
- **I made the decisions.** I chose the scope, the branches, how the app bar looks and which bonus features to build.
- **Checks on every branch.** Formatting, analyzer, tests and generated code.

### Prompt log

[![Open the AI prompt log](https://img.shields.io/badge/Open_the_AI_prompt_log-0891B2?style=for-the-badge)](docs/ai/AI_PROMPTS.md)

My prompts, grouped by chat session.

## Documentation

| Document | What's in it |
|---|---|
| [Architecture guide](docs/ARCHITECTURE.md) | Layers, folder map, mock API, state and read flow |
| [UX design](docs/UX_DESIGN.md) | How the screen looks and behaves, and why |
| [Implementation plans](docs/plans/README.md) | The plan for each branch, with decisions, edge cases and tests |
| [AI prompt log](docs/ai/AI_PROMPTS.md) | The prompts behind the build, by session |
| [AI rules](AGENTS.md) | How the AI had to work: planning, architecture, testing and Git |
| [CI workflow](.github/workflows/ci.yml) | What runs on each pull request |
| [Security policy](SECURITY.md) | How to report a problem |
