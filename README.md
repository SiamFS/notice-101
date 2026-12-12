# Notice 101

[![CI](https://github.com/SiamFS/notice-101/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/SiamFS/notice-101/actions/workflows/ci.yml)

A single-screen notice board for students, built with Flutter. Unread notices stand out and read ones fade back. Tapping a notice opens it in place and marks it read straight away. If the save fails, the notice goes back to unread and a snackbar offers Retry.

- [Run it](#run-it)
- [How to see every state](#how-to-see-every-state)
- [Architecture](#architecture)
- [Key decisions](#key-decisions)
- [Testing](#testing)
- [What I cut](#what-i-cut)
- [What I'd do with more time](#what-id-do-with-more-time)
- [How this scales](#how-this-scales)
- [How I used AI](#how-i-used-ai)
- [Screenshots](#screenshots)

## Run it

You need Flutter **3.50.2** (stable, Dart 3.14) and an Android emulator or phone (Android SDK with NDK 28.2), or Xcode for iOS.

```bash
flutter pub get
flutter run
```

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the app runs without code generation. After changing a `@riverpod`, `@freezed` or JSON model file, regenerate them:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Checks, the same ones CI runs:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Integration tests need a running emulator or phone:

```bash
flutter test integration_test
```

CI runs on pull requests into `main` and on pushes to `main`. It checks formatting, checks that the generated files are up to date, runs the analyzer and the tests, and builds a debug Android APK. `main` only accepts changes through a pull request with both CI jobs green.

## How to see every state

Every call to the mock API takes **5 seconds**, so loading and saving are easy to see.

| State | How to see it |
|---|---|
| Loading | Start the app. The title and five skeleton rows show for 5 s. |
| List | Wait for the load to finish. |
| Opened and marked read | Tap an unread notice. It opens in place, "New" disappears and the unread count drops at once. |
| Save failed | Long-press the "Notices" title (debug builds only), turn on **Fail next save**, then open an unread notice. After 5 s it goes back to unread and the snackbar shows **RETRY**. |
| Mark all read failed | Same switch, then tap **Mark all read**. Every notice it changed goes back to unread. |
| Error | Turn on airplane mode and pull to refresh (or start the app offline). Or use **Fail next load** in the debug sheet. **Retry** recovers once you are back online. |
| Empty | In `lib/features/notices/data/mock/mock_notices_adapter.dart`, find the `EMPTY-STATE TOGGLE` comment, comment out the line below it and uncomment the next one, then hot restart. |
| All caught up | Tap **Mark all read**, then the **Unread** chip. |
| Swipe and Undo | Swipe any notice left or right. It flips between read and unread, and after the save a snackbar offers **UNDO**. |
| Attachment | Notices 6, 9 and 12 in the mock data have a link. Tap the chip to open it. |
| Bangla | Tap the translate icon in the app bar. |
| Dark mode | Switch the phone to dark mode. |
| Read state after a restart | Open a notice, wait for the save, close the app fully and start it again. |

The debug sheet is reachable only in debug builds and has no visible button, so it never shows up in screenshots.

## Architecture

The app follows Flutter's [architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) and the naming of its [Compass case study](https://docs.flutter.dev/app-architecture/case-study): views and view models in `presentation/`, a `domain/` layer with the models and the repository contract, and a `data/` layer with services and the repository implementation.

```mermaid
flowchart LR
    P[presentation<br/>screens, widgets, view models] --> D[domain<br/>models, NoticesRepository, Failure]
    DA[data<br/>mock API, Dio client, storage, repository] --> D
    C[config/dependencies.dart] -. overrides noticesRepositoryProvider .-> DA
```

`presentation` never imports `data`. The only file that knows about `data` is `config/dependencies.dart`, which `main.dart` passes to `ProviderScope`. `test/architecture_test.dart` fails the build if any of these rules is broken.

```
lib/
  app/        MaterialApp.router, themes, locale
  config/     dependencies.dart, the composition root
  core/       theme tokens, l10n, Dio, connectivity, debug switches, link launcher
  routing/    go_router, as a provider
  features/notices/
    data/          mock adapter, API models, API client, storage, repository
    domain/        Notice, NoticeFeed, Failure, RelativeTime, NoticesRepository
    presentation/  view models and widgets
```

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

## Key decisions

Each one: what I decided, why, and what it costs.

**The mock API waits 5 seconds.**
The brief asks for 5 s in two places and "about half a second" in one. I went with 5 s, as one constant (`kMockDelay`), because it makes the skeleton and the optimistic update easy to see.
Trade-off: the app feels slow on purpose. Tests inject a zero delay.

**The mock lives inside Dio, as an `HttpClientAdapter`.**
The app's real network code runs unchanged: Dio, error mapping and JSON parsing. A real backend would only drop one override in `config/dependencies.dart`.
Trade-off: a little more code than returning a hard-coded list from the repository.

**Failures are never random.**
They come only from the debug switches ("fail next load", "fail next save", each fails once) and from having no connection (checked with `connectivity_plus`). So every error state can be shown on demand, and tests are not flaky.
Trade-off: the offline check is mine, not a real socket error. The error arrives after the 5 s delay, so Retry in airplane mode visibly loads again first.

**`published_at` is a full ISO date and time, and ages are measured against the server's `server_time`.**
The brief's example has a time only, which can't give "Yesterday" or a weekday. The demo data has a fixed `server_time` (10 Dec 2026, 12:00 in Dhaka), so the times read the same on any day and on a phone with the wrong clock.
Trade-off: "2 h ago" describes the server's frozen "now", not the real one.

**Filtering is client-side.**
The list is already loaded, so switching chips is instant instead of another 5 s wait. The mock still serves `GET /notices?filter=unread`, as the brief's API table lists it.
Trade-off: with thousands of notices this should move to the server with paging.

**Read state is optimistic and lives in its own kept-alive view model (`NoticeReadViewModel`).**
Pull to refresh rebuilds the feed's view model, and Riverpod 3 throws when a rebuilt provider's `Ref` is used. A save that was in flight would then lose its rollback. The read layer is never rebuilt, so a refresh during a save keeps the notice read, and a later failure still rolls back. A rollback restores exactly the notices that save changed, so it can't undo anything else.
I wrote this by hand instead of using Riverpod's Mutations API because that API is still experimental, and the hand-written version is short and easy to explain.
Trade-off: one more view model, and the list joins two sources (`displayedNotices`).

**Read state is saved on the phone only after the server confirms.**
It is stored with `shared_preferences` (`SharedPreferencesAsync`, the API its docs recommend for new code). A failed save leaves nothing behind to undo. On startup the mock server seeds itself from the same storage, so the app and the "server" agree after a restart.
Trade-off: closing the app during a save loses that read, because the server never confirmed it.

**Riverpod's automatic retry is off.**
Riverpod 3 retries failing providers by itself. That would hide the error state: "fail next load" fails once and the retry would succeed straight away. Retry is always the student's choice.

**The domain throws `Failure` instead of returning a `Result` type.**
Compass returns `Result`. Riverpod's `AsyncValue` already captures errors, so wrapping them in `Result` would mean doing it twice.
Trade-off: the compiler doesn't force callers to handle failures. Every repository method documents that it throws only `Failure`.

**A failed load shows the error view, even over an older list.**
Going offline and pulling to refresh then always ends in the same state, with Retry. Otherwise the old list would stay and nothing would seem to happen.
Trade-off: the student loses sight of notices already loaded until Retry works.

**RETRY in the snackbar is amber.**
The wireframe draws it amber, which is not one of the four brand colours. It gets its own theme token (`AppColors.snackbarAction`) instead of a literal, with a darker amber in dark mode for 5.1:1 contrast on the light snackbar.

**Unread never relies on colour alone.**
An unread notice has a bold title, a "New" label and full opacity; a read one is regular weight and faded. Screen readers hear "Unread".

**The language toggle is an icon, and the debug switches open from a long press on the title.**
"Mark all read" has to fit beside the title on a 360 dp phone at large text sizes, in Bangla too. A word-sized language button didn't leave room.
Trade-off: the toggle is less explicit, so it has a tooltip ("Switch to Bangla").

**Swipe Undo appears after the save, not at the swipe.**
The save takes 5 s. An Undo offered at once would race its own save and need a request queue.
Trade-off: Undo shows about 5 s after the swipe.

**Mark unread is a real save.**
Seven of the twelve mock notices start read. Without saving "unread", a swiped notice would come back read after a restart. So the mock has one route the brief's table doesn't list, `POST /notices/{id}/unread`, and the phone keeps a second set of ids.

**Only http and https links make an attachment chip.**
Relative paths, `mailto:` and `javascript:` links are dropped in the data layer, so a chip never fails to open or runs something other than a web page. Links open with `url_launcher` in the phone's browser or PDF viewer.

**`build.yaml` sets snake_case JSON once.**
The models need no `@JsonKey` annotations.

**Packages I chose myself** (the brief names the others): `shared_preferences` for local storage, `connectivity_plus` for the offline check, `intl` for Bangla digits, and `url_launcher` for attachments. There is no UI kit: the skeleton, badge and state views are built from theme tokens.

## Testing

253 unit and widget tests run in CI on every pull request. There are no real waits: the mock delay is injected, and widget tests move time with `tester.pump`. Fakes are hand-written (`testing/fakes/`), with no mocking package.

- **Data:** every mock route, each debug switch failing exactly once, offline giving a connection error, unknown routes giving 404, API model to domain mapping, link filtering, `DioException` to `Failure`, the read and unread sets saved on the phone, and the merge of server and phone state.
- **Domain:** relative time against `server_time`, text by language, attachment names.
- **View models:**
  - Read shows at once, persists on success, and rolls back on failure with a snackbar event.
  - A double tap sends one request.
  - A refresh during a save keeps the change.
  - A failed mark-all restores exactly what it changed.
  - Swipe and Undo.
- **Widgets:**
  - The 5-row skeleton, and the empty, error and caught-up views.
  - Retry, and pull to refresh on every view.
  - Expand in place, and the snackbar's Retry and timing.
  - Semantics, Bangla, and no overflow on a 360 dp phone at double text size.
- **Wiring and rules:** `dependencies_test.dart` runs the real app wiring, including a restart. `architecture_test.dart` checks the layer rules. `translations_test.dart` checks that `en.json` and `bn.json` have the same keys.
- **Integration** (`integration_test/`, on an emulator): launch, then open a notice, then restart, and it is still read. Fail a save, roll back, then Retry. Swipe a read notice to unread, restart, and it is still unread.

No golden tests, because they break across fonts and operating systems. No coverage target: each requirement has a test that proves it.

## What I cut

- **Known limits:**
  - Two failures close together show only the latest snackbar. The other notice is already back to unread and can simply be opened again.
  - RETRY on a failed "Mark all read" does nothing while a single save is still running.
  - Opening a card while its own unread save is running opens it but leaves it unread.
  - The integration tests stub the connection as online, so airplane mode is a manual check.
- No real backend, no accounts, and no paging. The brief asks for a mock.
- No push notifications and no offline cache of the notices themselves. Only the read state is stored.
- No golden tests and no coverage gate (see [Testing](#testing)).

## What I'd do with more time

- Cache the last loaded list, so offline shows old notices with a banner instead of the error view.
- Queue saves made offline and send them when the connection returns.
- Paging and server-side filtering for long lists.
- Run the integration tests in CI on an Android emulator.
- A per-notice save queue, so Undo could appear at the moment of the swipe.

## How this scales

One app with feature folders is the right size for one feature. This matches Flutter's [Compass app](https://docs.flutter.dev/app-architecture/case-study) and Code With Andrea's [feature-first layout](https://codewithandrea.com/articles/flutter-project-structure/). Very Good Ventures also keeps small apps in one package with [layers](https://verygood.ventures/blog/very-good-flutter-architecture).

Past about three features, or once several apps share code, I would move to one package per feature and per layer in a Dart pub workspace. That is Very Good Ventures' [feature-first clean architecture](https://engineering.verygood.ventures/architecture/ffca/overview/), with `core` as a shared package. The rules `architecture_test.dart` checks today would then be package dependencies that the compiler enforces.

## How I used AI

I built this with Claude Code in VS Code, which the brief allows. How I worked:

- **Rules file.** A rules file for the AI (`AGENTS.md`) held the brief's requirements, the architecture rules and the definition of done. It is kept out of the repo.
- **Plan before code.** For every branch, the AI first wrote a plan: files, scenarios, edge cases, an audit against the brief and optimizations. I approved it before any code was written.
- **I made the decisions.** I chose the scope, the branch structure, the 5 s delay, how the app bar should look, and the bonus features. I also reviewed every commit message and approved every commit and pull request.
- **Every branch was verified.** Format, analyze, tests and the generated-code check ran on each commit, plus a separate code review before merging.

The prompts that shaped the build, grouped by stage and lightly edited: [docs/ai/AI_PROMPTS.md](docs/ai/AI_PROMPTS.md).

## Screenshots

Not added yet. They will be taken on one emulator, all at the same size, and saved in `docs/screenshots/`:
- list
- opened notice
- save failed
- loading
- empty
- error
- all caught up
- dark mode
- Bangla

There will also be a 30-second screen recording.
