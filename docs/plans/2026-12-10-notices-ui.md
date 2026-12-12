# Plan: notices screen (`feature/notices-ui`)

**Goal:** The single Notices screen: list, All/Unread/category chips, unread badge, tap to expand in place, and the loading, empty, error and caught-up states with pull to refresh. No mark-as-read yet (that is `feature/optimistic-read`).

**Architecture:** MVVM, as in Flutter's architecture recommendations. `NoticesViewModel` (AsyncNotifier<NoticeFeed>) loads from `noticesRepositoryProvider`; small derived providers compute the visible list and unread count; widgets only render. Presentation imports `domain/` and `core/` only.

**Tech Stack:** Flutter 3.50.2, material_ui, flutter_riverpod 3 + riverpod_annotation codegen, freezed, easy_localization, intl.

**Based on:** the brief's Screens, States, UI/UX and Must have sections.

## Why this approach

The brief describes a calm list with a few clear states. The work is in always showing the right one. So state lives in small view models, and widgets only draw it.

| Choice | Why it fits this app | The other way |
|---|---|---|
| Filter the loaded list | The 12 notices are already in memory, so a chip responds at once | Ask the server each time, which means a 5 second wait for each tap |
| Compute the unread count | It can't disagree with the list | A separate counter, updated by hand on every change and rollback |
| Keep open cards in a view model | A card stays open when the language changes or the list rebuilds it | State inside each card, which is lost when the list removes it |
| One `switch` picks the view | The order of the cases is the behaviour, in one place that is easy to test | `isLoading` and `hasError` checks spread over several widgets |
| A failed load always shows the error view | Going offline always leads to the error and Retry the brief asks for | Keep the old list, which can look as if nothing happened |

**What it costs:** after a failed refresh, notices that had already loaded are hidden until Retry works.

## Rules for every task

- `import 'package:material_ui/material_ui.dart'`, never `flutter/material.dart`.
- Providers via `@riverpod` codegen only; run `dart run build_runner build --delete-conflicting-outputs` after every annotated edit.
- No hard-coded user strings, colours or spacing: `context.tr`, `colorScheme`, `textTheme`, `context.spacing`, `context.appColors`.
- `en.json` and `bn.json` keys identical (`test/translations_test.dart` checks). Bangla typed by hand, never pasted from the PDF.
- Bangla digits through `localizedNumber(value, languageCode)`.
- Tests: hand-written fakes in `testing/fakes/`, no mocking packages, no real waits, no goldens.
- Comments say why, no doc citations, no em dashes.
- Each commit passes format, build_runner-clean, analyze, test on its own.

## Copy (exact)

| key | en | bn |
|---|---|---|
| `notices.loading` (semantics) | Loading notices | বিজ্ঞপ্তি লোড হচ্ছে |
| `filters.all` | All | সব |
| `filters.unread` | Unread | অপঠিত |
| `categories.exams` | Exams | পরীক্ষা |
| `categories.classes` | Classes | ক্লাস |
| `categories.general` | General | সাধারণ |
| `notice.new` | New | নতুন |
| `notice.unread` (semantics) | Unread | অপঠিত |
| `notice.expandHint` (semantics) | Show full notice | পুরো বিজ্ঞপ্তি দেখুন |
| `notice.collapseHint` (semantics) | Hide full notice | বিজ্ঞপ্তি ছোট করুন |
| `badge.unread` (semantics, `{count}`) | {count} unread | {count}টি অপঠিত |
| `time.justNow` | Just now | এইমাত্র |
| `time.minutesAgo` (`{n}`) | {n} min ago | {n} মিনিট আগে |
| `time.hoursAgo` (`{n}`) | {n} h ago | {n} ঘণ্টা আগে |
| `time.yesterday` | Yesterday | গতকাল |
| `empty.title` | No notices yet | এখনো কোনো বিজ্ঞপ্তি নেই |
| `empty.message` | New notices from your school show up here | স্কুলের নতুন বিজ্ঞপ্তি এখানে দেখা যাবে |
| `error.title` | Couldn't load notices | বিজ্ঞপ্তি লোড করা যায়নি |
| `error.message` | Check your connection and try again. | সংযোগ দেখে আবার চেষ্টা করুন। |
| `error.retry` | Retry | আবার চেষ্টা |
| `error.refreshFailed` | Couldn't refresh | রিফ্রেশ করা যায়নি |
| `caughtUp.title` | You're all caught up | সব পড়া হয়ে গেছে |
| `caughtUp.message` | No unread notices right now. | এখন কোনো অপঠিত বিজ্ঞপ্তি নেই। |
| `debug.title` | Debug switches | ডিবাগ সুইচ |
| `debug.failNextLoad` | Fail next load | পরের লোড ব্যর্থ করুন |
| `debug.tooltip` | Debug menu | ডিবাগ মেনু |

Weekday and date: `DateFormat.E(languageCode)` / `DateFormat.MMMd(languageCode)` from intl (already localized, Bangla digits included). Meta line: `'$time · $category'`.

## What to check most carefully

1. Refresh fails while a list is on screen: list stays, "Couldn't refresh" snackbar, no error view. (Task 4, widget test `keeps the list and shows a snackbar when refresh fails`.)
2. Retry from the error view must show skeletons again, not the stale error (AsyncLoading after an error has `hasValue == false`). (Task 4, `retry shows the skeleton then the list`.)
3. Large text (2× scale) with long Bangla titles: no overflow in chips or cards. (Task 3, `no overflow at 2x text scale in Bangla`.)
4. Expanded state survives scrolling a card off screen and back, and a locale switch. (Task 3, `expanded card stays open after locale switch`.)
5. Unread filter + list with 0 unread shows caught-up, while All with 0 notices shows the empty view, never the other way round. (Task 4, two tests.)

---

### Task 0: CI coverage report (commit `ci: report test coverage without a threshold`)

**Files:** Modify `.github/workflows/ci.yml` (Test step + new step after it).

- Test step: `flutter test --coverage --test-randomize-ordering-seed random`.
- New step `Coverage summary`: awk over `coverage/lcov.info`, skipping `SF:` paths ending `.g.dart` / `.freezed.dart`; sums `LF`/`LH`; prints `Line coverage (generated files excluded): X% (LH/LF)`; appends a markdown table (file, %) plus one line "Files no test imports are not listed" to `$GITHUB_STEP_SUMMARY`. Missing file or LF=0 prints "No coverage data" and exits 0. Never exits non-zero.
- Verify locally: `flutter test --coverage` then run the same awk in Git Bash on `coverage/lcov.info`; the number is plausible and generated files are absent.

### Task 1: Template leftovers (commit `chore: remove template comments from pubspec`)

**Files:** Modify `pubspec.yaml`.

- Delete the Flutter template comment blocks (publish_to explanation, version explanation, "dependencies specify", Cupertino Icons, flutter_lints explainer). Keep the shared_preferences_platform_interface comment. No dependency changes.
- `flutter pub get --enforce-lockfile` succeeds, lockfile unchanged.

### Task 2: View models (commit `feat(notices): add notices view model with filters`), TDD

**Files:**
- Create `testing/fakes/fake_notices_repository.dart`
- Create `lib/features/notices/presentation/view_models/notices_view_model.dart`
- Create `lib/features/notices/presentation/view_models/notice_filter_view_model.dart`
- Create `lib/features/notices/presentation/view_models/expanded_notices_view_model.dart`
- Tests: `test/features/notices/presentation/view_models/{notices_view_model,notice_filter_view_model,expanded_notices_view_model}_test.dart`

**Interfaces (produced):**
- `class FakeNoticesRepository implements NoticesRepository` with `NoticeFeed feed`, `Failure? failNextFetch` (thrown once then cleared), `Completer<void>? holdFetch` (fetch awaits it when set), `int fetchCount`; `markRead`/`markAllRead` throw `UnimplementedError` (next branch). Plus `Notice testNotice({String id, NoticeCategory category, bool isRead, ...})` and `NoticeFeed testFeed(List<Notice>)` helpers with a fixed `serverTime` `DateTime.utc(2026, 12, 10, 6)`.
- `@riverpod class NoticesViewModel extends _$NoticesViewModel` → `Future<NoticeFeed> build()` returns `ref.watch(noticesRepositoryProvider).fetchNotices()`; `Future<void> refresh()` = `ref.invalidateSelf()` then `await future`, swallowing `Failure` (the error lives in state). Provider: `noticesViewModelProvider`.
- `sealed class NoticeFilter` with `AllFilter`, `UnreadFilter`, `CategoryFilter(NoticeCategory category)` (plain `final class`es with `==`/`hashCode`, const constructors) and `bool matches(Notice n)`.
- `@riverpod class NoticeFilterViewModel` → state `NoticeFilter` (default `AllFilter()`), `void select(NoticeFilter f)`.
- `@riverpod List<Notice>? visibleNotices(Ref ref)`: null while no data; else notices filtered by current filter, in feed order.
- `@riverpod int unreadCount(Ref ref)`: 0 while no data.
- `@riverpod class ExpandedNoticesViewModel` → `Set<String>`, `void toggle(String id)`; plus `@riverpod bool isNoticeExpanded(Ref ref, String id)` selecting from it.

- Write failing tests with `ProviderContainer.test(overrides: [noticesRepositoryProvider.overrideWithValue(fake)])`:
  - `loads the feed from the repository` → `await container.read(noticesViewModelProvider.future)` equals `fake.feed`.
  - `load failure becomes AsyncError with the Failure` → `failNextFetch = NetworkFailure()`; state `hasError`, `error is NetworkFailure`, `hasValue == false`.
  - `refresh keeps the old feed while loading` → hold fetch; after `refresh()` starts, state `isRefreshing == true` and `value == old feed`.
  - `refresh failure keeps the old feed` → `hasError && value == old feed`; `refresh()` completes without throwing.
  - `retry after error has no value while loading` → after error, `invalidate`; state `isLoading && !hasValue`.
  - filter: `AllFilter shows all`, `UnreadFilter shows only unread`, `CategoryFilter(exams) shows only exams`, `visibleNotices is null before data`.
  - `unreadCount counts unread across all notices regardless of filter`.
  - expanded: `toggle opens then closes`, `isNoticeExpanded only true for that id`.
- Run `flutter test test/features/notices/presentation` → FAIL (undefined names).
- Implement; run build_runner; tests PASS. `architecture_test.dart` still passes.
- definition of done (format, analyze, all tests, `git status` clean after build_runner).

### Task 3: List UI (commit `feat(notices): add notice list, cards and filter chips`)

**Files:**
- Create `lib/features/notices/presentation/widgets/{notice_card,filter_chips_bar,unread_badge,relative_time_text,notice_category_text}.dart`
- Modify `lib/features/notices/presentation/widgets/notices_screen.dart` (ConsumerWidget; data branch only in this task, loading/error placeholders replaced in Task 4)
- Modify `assets/translations/{en,bn}.json` (keys from Copy table used by this task)
- Tests: `test/features/notices/presentation/widgets/{notice_card,filter_chips_bar,notices_screen_list}_test.dart`, shared pump helper `testing/pump_app.dart` (`Future<void> pumpApp(WidgetTester, {required Widget child, List<Override> overrides, Locale locale})` wrapping ProviderScope + EasyLocalization + MaterialApp with `AppTheme.light`).

**Interfaces:**
- `String relativeTimeText(BuildContext context, RelativeTime t)` (top-level in `relative_time_text.dart`).
- `String categoryLabel(BuildContext context, NoticeCategory c)` and `IconData categoryIcon(NoticeCategory c)` (exams → `Icons.campaign_outlined`, classes → `Icons.videocam_outlined`, general → `Icons.description_outlined`).
- `NoticeCard({required Notice notice, required DateTime serverTime})`: ConsumerWidget; watches `isNoticeExpandedProvider(notice.id)`; tap → `ExpandedNoticesViewModel.toggle`. Unread: bold title, "New" in `appColors.newLabel`, icon full opacity. Read and collapsed: whole card `Opacity` ~0.55 (a theme-free constant is fine since it is not a colour, name it `_readOpacity`). Expanded: full opacity, body text under the meta line inside `AnimatedSize`. Collapsed title `maxLines: 2`. Semantics: `button: true`, `expanded: bool`, label prefixed with `notice.unread` when unread, `onTapHint` expand/collapse hint.
- `UnreadBadge({required int count})`: hidden when 0; primary pill, `localizedNumber`; semantics `badge.unread`.
- `FilterChipsBar()`: `Wrap` of `ChoiceChip`s: All, Unread (+badge), Exams, Classes, General.

- Failing widget tests:
  - `shows title, meta and New for an unread notice` (`2 h ago · Exams`, `New`).
  - `read notice has no New label and is faded` (find `Opacity` with `< 1`).
  - `tap expands in place and shows the body; tap again hides it`.
  - `unread notice semantics label starts with Unread`.
  - `tapping Unread chip shows only unread cards`; `badge shows unread count` next to title and on chip.
  - `switching to Bangla changes titles, chip labels and digits` (`২ ঘণ্টা আগে`).
  - `expanded card stays open after locale switch`.
  - `no overflow at 2x text scale in Bangla` (`MediaQuery` textScaler 2.0; `tester.takeException()` is null).
  - relative time: one test per `RelativeTime` case in en and bn.
- Implement; ListView.builder with `ValueKey(notice.id)`; tests PASS; definition of done.

### Task 4: States + pull to refresh (commit `feat(notices): add loading, empty, error and caught-up states`)

**Files:**
- Create `widgets/{notices_skeleton,empty_view,error_view,caught_up_view,state_message}.dart` (`StateMessage` = circle icon + title + message + optional action, shared by the three views).
- Modify `notices_screen.dart`, translations.
- Test: `test/features/notices/presentation/widgets/notices_screen_states_test.dart`

**Screen rules (exact precedence):**
1. `hasValue` → list (or caught-up if filter is Unread and visible is empty, or empty view if feed has 0 notices). Chips and badge shown.
2. else `hasError` → `ErrorView` (Retry → `ref.invalidate(noticesViewModelProvider)`).
3. else → `NoticesSkeleton` (5 rows: square + long bar + short bar, `appColors.skeleton`, `Semantics(label: notices.loading)`), header title only.
- `RefreshIndicator(onRefresh: notifier.refresh)` wraps all three content kinds; empty/error/caught-up sit in a `CustomScrollView` with `SliverFillRemaining` and `AlwaysScrollableScrollPhysics`.
- `ref.listen(noticesViewModelProvider)`: when next `hasError && hasValue` (refresh failed) → `SnackBar(error.refreshFailed)`.

- Failing tests (fake held by Completer, so no real waits):
  - `shows 5 skeleton rows and no chips while loading`.
  - `shows the empty view when there are no notices`.
  - `shows the error view and Retry loads the list` / `retry shows the skeleton then the list`.
  - `Unread filter with nothing unread shows You're all caught up`.
  - `All filter with zero notices shows empty view, not caught up`.
  - `pull to refresh keeps the list visible` (drag `RefreshIndicator`, list still found while held).
  - `keeps the list and shows a snackbar when refresh fails`.
  - `error view can be pulled to refresh`.
- Implement; PASS; definition of done.

### Task 5: Debug menu (commit `feat(notices): add debug menu to fail the next load`)

**Files:** Create `widgets/debug_menu_button.dart`; modify `notices_screen.dart` (action shown only `if (kDebugMode)`), translations. Test `debug_menu_button_test.dart`.

- Failing test: `toggling Fail next load sets the switch` → open sheet, tap `SwitchListTile`, `container.read(debugSwitchesProvider).failNextLoad == true`.
- Implement: `IconButton(Icons.bug_report_outlined)` → `showModalBottomSheet` with a `StatefulBuilder` + `SwitchListTile` bound to `debugSwitchesProvider` (mutable config, so local rebuild).
- PASS; definition of done.

### Task 6: Finish

- Full definition of done; `grep -r "features/notices/data" lib/features/notices/presentation` empty.
- Manual on emulator: 5 s skeleton, list, expand, chips, Bangla, dark mode, airplane mode → error → reconnect → Retry, empty toggle, debug fail-next-load. Report what was and wasn't checked.
- Code review before opening the pull request.

---

## As built
The structure matches the plan. Matches: sealed `NoticeFilter` with `==`, `NoticeFilterViewModel`, `visibleNotices` (null before data), `unreadCount`, `ExpandedNoticesViewModel` + `isNoticeExpanded`, fake repository fetch API (`failNextFetch`, `holdFetch`, `fetchCount`, `testNotice`, `testFeed`), `testing/pump_app.dart`, category icons, 5 skeleton rows, `StateMessage`, chips in a `Wrap`, CI coverage (f67d5d9), pubspec cleanup (ae1eaa3).

| Plan said | Code now | Why |
|---|---|---|
| `hasValue` first; failed refresh keeps the list + "Couldn't refresh" snackbar | `hasError && !isLoading` first: a failed refresh shows the error view; no `error.refreshFailed` key | so offline + refresh always reaches the error state; tested |
| two commits (tasks 3 and 4) | one commit 2a8abfe | one logical change |
| `notice_category_text.dart` | `notice_category_labels.dart` | naming |
| `ListView.builder` | `notices_list.dart` with `CustomScrollView` + `SliverList.separated`, plus `full_height_scroll_view.dart` | chips, list and empty views in one scroll view so pull to refresh works everywhere |
| test files per area | merged into `notices_screen_test.dart`, `notice_card_test.dart`, `relative_time_text_test.dart`, `debug_sheet_test.dart` | fewer, larger files |
| test "expanded card survives scrolling off screen" | **missing**; only the locale-switch case is tested | gap, could be added |
| read opacity ~0.55 | 0.7 with `AnimatedOpacity` | readable meta text |
| filter and expanded view models plain `@riverpod` | both `@Riverpod(keepAlive: true)` | keep state when no chip/card is on screen |
| filters read the feed | read `displayedNoticesProvider`; `NoticesViewModel` kept alive | feature/optimistic-read |
| Unread shows unread only | keeps cards opened under Unread; switching to Unread closes others | feature/optimistic-read (D7) |
| `debug_menu_button.dart` bug icon, Fail next load | `debug_sheet.dart`, long-press title, + Fail next save | feature/optimistic-read |
| fake `markRead` / `markAllRead` throw `UnimplementedError` | real saves with `failNextSave`, `holdSave` and recorded calls (`testing/fakes/fake_notices_repository.dart`) | feature/optimistic-read (cc8b677) |
| (not planned) | a category with zero matches shows "No notices yet" | unreachable with current mock data |
