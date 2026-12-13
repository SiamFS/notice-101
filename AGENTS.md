# Notice 101: rules for AI agents

These are the rules any AI coding agent follows in this repository. People can read them as a summary of how the project is built.

The assessment brief is the source of truth for requirements. It is private, so it isn't in the repository. If this file and the brief disagree, the brief wins: say so, don't guess.

## Contents

1. [The project](#1-the-project)
2. [How to work on a task](#2-how-to-work-on-a-task)
3. [Stack](#3-stack)
4. [Architecture](#4-architecture)
5. [Mock API](#5-mock-api)
6. [State and read logic](#6-state-and-read-logic)
7. [Screen states and behaviour](#7-screen-states-and-behaviour)
8. [Theme and language](#8-theme-and-language)
9. [Code style](#9-code-style)
10. [Testing](#10-testing)
11. [Git and pull requests](#11-git-and-pull-requests)
12. [Documentation](#12-documentation)
13. [Definition of done](#13-definition-of-done)

## 1. The project

Notice 101 is a single-screen Flutter notice board for students.

- Unread notices stand out, and read ones fade back.
- Tapping a notice opens it in place and marks it read at once.
- If the save fails, the notice goes back to unread and a snackbar offers Retry. Raw errors are never shown.
- The mood is calm, clear and scannable.

**Scope is the brief, nothing more.** The required items come first, then the bonus items. Tests, CI and docs are support, not features.

**Keep the code simple, explicit and small.** The person submitting it must be able to explain every file and every choice.

## 2. How to work on a task

### Read first

- Check the brief, text and wireframes, before planning or deciding. Name the section that supports each decision. Say when the brief is silent and a choice was made.
- Read the current docs before using a Flutter, Dart or package API. Don't rely on memory, because APIs change. Local copies are in `.docs/` (git-ignored, map in `.docs/INDEX.md`, refreshed with `bash .docs/update.sh`). Name the doc used.

### Plan before code

Every feature or change starts with a plan, and **waits for approval**. While planning, change nothing except the plan file. The plan has five parts:

1. **Implementation:** files to create or change, in order, and why.
2. **Scenarios:** every realistic situation, each with its expected result. Include each screen state, restart, language switch and the debug switches.
3. **Edge cases:** what can go wrong in each one, such as failures, bad data, double taps, being offline, overlapping requests and dark mode. Say how each is handled.
4. **Audit:** the plan checked against the brief, the architecture rules and the definition of done. Each scenario and edge case maps to a test or a manual check.
5. **Optimization:** performance, code size and simplicity.

Record every decision as decision, reason and trade-off. Working copies go in `.docs/plans/`, which is never committed. Finished plans are copied to [`docs/plans/`](docs/plans/README.md), without private notes.

### Trust code, not comments

- Comments, docs and commit messages are claims. Read the code before saying how something works.
- Prove behaviour with a test or by running the app. If it can't be checked, say it is unverified.
- When a comment and the code disagree, fix whichever is wrong, and look for the same mistake elsewhere.

### Finish properly

- No quick hacks, skipped error handling or "TODO later". The same standard applies to CI, platform config, Git history and docs.
- Look for leftover placeholders before calling a branch done. Fix them, or list them in the README under "What I cut".
- Run the [definition of done](#13-definition-of-done) and report the result. Never claim something works without running it.
- Don't deploy, sign or publish builds unless asked.

If the Superpowers skills are available, use brainstorming, writing plans, test-driven development, systematic debugging, verification and code review. Don't use worktrees or parallel agents: the app is too small to need them. This file wins over any skill.

## 3. Stack

| Concern | Package | Chosen by |
|---|---|---|
| Framework | Flutter 3.50.2, Dart 3 | Brief (latest stable) |
| State | `flutter_riverpod` 3, `riverpod_annotation` 4 | Brief |
| Routing | `go_router` 18 | Brief |
| HTTP | `dio` 5 with a mock `HttpClientAdapter` | Brief |
| Models | `freezed` 4, `json_serializable` | Brief |
| Languages | `easy_localization` 3 | Brief |
| Local storage | `shared_preferences` 2 | Us |
| Offline check | `connectivity_plus` 7 | Us |
| Bangla digits and dates | `intl` | Us |
| Opening attachments | `url_launcher` 6 | Us |
| UI | `material_ui` (Material 3), no UI kit | Us |

- **Don't replace a package the brief names.** Don't add one without a clear reason, and record it in the README under "Key decisions".
- **Riverpod uses code generation only:** `@riverpod`, no hand-written providers.
- **Import Material from `package:material_ui/material_ui.dart`,** never from `package:flutter/material.dart`. Flutter 3.50 moved it out of the SDK. `app.dart` therefore passes only easy_localization's translation delegate, plus `GlobalMaterialLocalizations.delegates`.
- **`riverpod_lint` is an analyzer plugin,** enabled under `plugins:` in `analysis_options.yaml`. Don't add `custom_lint`.
- **`build.yaml` sets `field_rename: snake` once,** so models need no JSON annotations.

## 4. Architecture

The app follows Flutter's [architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) and the names used in its Compass sample. The [architecture guide](docs/ARCHITECTURE.md) has the folder map and diagrams.

### Layer rules

These are strict, and [`architecture_test.dart`](test/architecture_test.dart) checks them in CI.

- `presentation/` never imports `data/`. It uses only `domain/` and `core/`.
- `domain/` holds models, failures and the repository contract. It has no Flutter UI and no Dio.
- `data/` implements the contract, turns API models into domain models, and turns errors into a domain `Failure`.
- `core/` imports no feature.
- `config/dependencies.dart` is the only file outside `data/` that imports `data/`.

One exception: `notices_repository.dart` in `domain/` imports Riverpod to declare its provider, so view models can read the contract without knowing about `data/`.

### Design rules

- **Repository and services.** The contract is an abstract class. Services make the Dio and storage calls.
- **MVVM.** View models hold state and logic. Widgets only show, hide, lay out and animate.
- **One direction.** Data flows from repository to view model to widget. User actions go back as view model methods.
- **Each action owns its running and error state,** and refuses to run twice.
- **Immutable models** with freezed. API models and domain models are separate.
- **No global objects.** Everything is a Riverpod provider, including the router.
- **Names show the role:** `*Repository`, `*RepositoryRemote`, `*ApiClient`, `*Service`, `*ApiModel`, `*ViewModel`, `*Screen`.

We differ from Compass in one way. It returns a `Result` type, while we throw a `Failure`, because Riverpod's `AsyncValue` already captures errors.

## 5. Mock API

A Dio `HttpClientAdapter` reads `assets/mock/notices.json` once and keeps the read flags in memory.

| Call | Returns |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | The same shape, unread only |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }`. Added for the swipe; the brief doesn't list it |
| `POST /notices/read-all` | `200 { updated: <count> }` |

- **Delay:** one constant, `kMockDelay`, of 5 seconds. The brief says 5 seconds twice and "about half a second" once.
- **After a successful save,** the next `GET` returns the new state.
- **No random errors.** A request fails only when a debug switch is on (once, then the switch turns itself off) or the phone is offline.
- **Unknown route or id:** 404. **Unknown filter:** 400.
- **Empty state:** the line marked `// EMPTY-STATE TOGGLE:` can be swapped to return no notices.

### Mock data

- Exactly 12 notices. The brief gives the first five.
- `published_at` is a full date and time, so "Yesterday" and weekdays can be worked out. Ages are measured against `server_time`, not the phone's clock.
- Type Bangla from the rendered page of the brief. Text copied out of the PDF is broken.
- All data is fictional.

## 6. State and read logic

### Two view models

- `NoticesViewModel` holds the notices from the server, and `refresh()`.
- `NoticeReadViewModel` holds changes made on the phone, and the commands `openOrClose`, `markRead`, `markUnread`, `swipe` and `markAllRead`.

They are separate because pull to refresh rebuilds the first one. A save running inside it would lose its rollback. The second is never rebuilt.

`displayedNotices` joins the two. The list, the unread count and the filters are all computed from it, and never stored separately.

### Which value wins

1. A change made in this run (`overrides`), saving or saved.
2. The ids saved on the phone (`read_notice_ids`, `unread_notice_ids`).
3. The server's `is_read`.

The phone is written only after the server confirms. A rollback never touches it.

### Saving

1. Stop if the notice is already in that state or is being saved. This is the double-tap guard.
2. Change the screen at once, before any `await`.
3. Save through the repository.
4. On failure, put back exactly what this save changed, never a copy of the whole list. If it was being marked read, close the card. Send an event for the snackbar.

- After every `await`, check `ref.mounted`.
- Mark all read is off while anything is saving.
- Undo is offered after a swipe is saved, and is a normal save the other way.
- Snackbars are shown by the screen through `ref.listen`. Providers never hold a `BuildContext`.
- Riverpod's automatic retry stays off, so retrying is always the student's choice.

## 7. Screen states and behaviour

| State | What shows |
|---|---|
| Loading | Title, language button and 5 skeleton rows. No chips or "Mark all read" |
| Empty | "No notices yet" |
| Error | "Couldn't load notices" with a Retry button, even over an older list |
| Nothing unread | "You're all caught up" |
| Save failed | The notice is unread again, with a snackbar and RETRY |

- Pull to refresh works on the list and on every message view. The list stays visible while it reloads.
- **Unread never relies on colour alone:** bold title, "New" label, full opacity, and "Unread" for screen readers.
- The unread count appears once, on the Unread chip.
- Chips are All, Unread, Exams, Classes and General. Filtering happens on the loaded list.
- Cards open in place with `AnimatedSize`. Several can be open.
- A card opened under Unread stays until it is closed. Switching to Unread closes cards opened elsewhere.
- The snackbar closes after 6 seconds, or stays while a screen reader is on.
- The debug switches open by long-pressing the title, in debug builds and in builds made with `--dart-define=DEBUG_MENU=true`.

[UX design](docs/UX_DESIGN.md) gives the reason for each of these.

## 8. Theme and language

| Colour | Hex | Used for |
|---|---|---|
| Primary | `#0891B2` | Selected chip, buttons, "New" label, badge |
| Primary container | `#E6F6FA` | Icon tiles, empty view |
| Ink | `#0F2530` | Text and snackbar |
| Danger | `#E5484D` | Error view |

- Both themes come from `ColorScheme.fromSeed` with the primary colour.
- **No hard-coded colours or spacing in widgets.** Use `colorScheme`, `textTheme`, `AppSpacing` and `AppColors`.
- **No hard-coded text,** including snackbars, screen reader labels and relative times. `en.json` and `bn.json` must have the same keys.
- Notices carry both languages. The domain model picks one, not the widgets.
- Counts and times use Bangla digits in Bangla.
- The language button names the language it switches to: `বাং` or `EN`.
- Switching language fades the screen in, except when the phone's "Remove animations" setting is on.

## 9. Code style

- Use Dart 3 features where they help: sealed classes, `switch` expressions, records.
- One widget per file, kept small. Use `const` wherever possible.
- No `print`. Use `debugPrint` only behind `kDebugMode`.
- No `dynamic`, except when parsing JSON in `data/`.
- Comments say **why**, in plain words. Don't point to documents, branches or tasks, which go out of date. Update comments when code moves.

After changing a `@riverpod` or `@freezed` file, or a doc comment on one, rebuild:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Generated files are committed, so the app runs without this step.

## 10. Testing

- Every requirement in the brief has a test that proves it. There is no coverage target.
- Write logic tests first. Each feature branch ships its own tests.
- Use hand-written fakes from `testing/fakes/`, with no mocking package.
- No real waits. The mock delay is injected, and widget tests move time forward.
- No golden tests, because they break across fonts and operating systems.
- Unit and widget tests run in CI. Integration tests run on an emulator before a merge.

## 11. Git and pull requests

### Branches and approval

- `main` is protected. Work reaches it through a pull request with both CI jobs passed or skipped.
- One branch per meaningful piece of work, not per small edit. Merged branches are kept.
- **Never commit without approval.** Show the branch, the files and the exact message first.
- Never push, merge or force-push unless asked. Never rewrite `main`.
- No AI attribution in commits or pull requests. The README says how AI was used.
- If a CI job is added or renamed, update the `protect-main` ruleset too.

### Commits

- `type(scope): summary`, in the imperative, lowercase after the colon, no full stop, 72 characters at most.
- The body says why, and anything a reviewer can't see in the diff.
- One logical change per commit. Each one builds and passes the tests.

### Pull requests

- Start with the problem and the outcome. Then decisions, how to check them, and what isn't done.
- Use real numbers. Tick a box only after running the check.
- Add screenshots for UI changes.
- Merge with a merge commit, not a squash or rebase.

## 12. Documentation

Write for someone who has never seen the project. Use short sentences, plain words and specific facts. Avoid filler words, em dashes, emoji, and claims nobody checked.

| Document | Purpose |
|---|---|
| [README](README.md) | Run the app, see every state, key decisions, what was cut |
| [Architecture guide](docs/ARCHITECTURE.md) | How the code fits together |
| [UX design](docs/UX_DESIGN.md) | How the screen behaves, and why |
| [Implementation plans](docs/plans/README.md) | The plan behind each branch |
| [AI prompt log](docs/ai/AI_PROMPTS.md) | The prompts behind the build |

- **Prompt log:** add the user's prompts to `docs/ai/AI_PROMPTS.md` automatically, without being asked. Follow the file's structure: one section per chat session with its date, and one bullet per prompt, in order. Remove private data. The word-for-word record stays in `.docs/`.
- **Keep docs true.** When behaviour changes, update every document that describes it.
- **Never commit** the brief, `.docs/`, `CLAUDE.md` or secrets.

## 13. Definition of done

Run these, and report the results:

```bash
dart format .                                              # changes nothing
dart run build_runner build --delete-conflicting-outputs   # changes nothing
flutter analyze                                            # no issues
flutter test                                               # all pass
```

Then check:

- [ ] `presentation/` has no imports from `data/`
- [ ] No hard-coded text, colours or spacing, and both translation files have the same keys
- [ ] The skeleton shows for 5 seconds, then the list
- [ ] A tap opens the notice in place, and "New" and the count change at once
- [ ] A failed save goes back to unread, and Retry works
- [ ] A failed Mark all read restores every notice it changed
- [ ] A double tap sends one request
- [ ] Read state survives a restart
- [ ] Airplane mode shows the error view, and Retry works after reconnecting
- [ ] Light and dark mode both look right

If something can't be checked, for example because no device is available, say so.
