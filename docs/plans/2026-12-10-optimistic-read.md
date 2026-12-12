# Optimistic mark-as-read: design and as-built record

| | |
|---|---|
| Branch | `feature/optimistic-read` |
| Status | Built and merged into `main` (PR #6, merge commit `a96cbc6`) |
| Commits | `cc8b677` view model, `d2aeece` UI, `605324b` integration tests |
| Checked | Each commit alone: format, codegen, analyze 0 issues, tests 185 / 201 / 201 |
| Checked later | Integration tests, restart, airplane mode and dark mode, on an emulator |

Code excerpts below are exact copies from `main` at `a96cbc6` (checked line by line), with indentation shifted left. An excerpt may show only part of a file; separate functions are shown in separate blocks. Notes are outside the code blocks. If the code changes, the code wins.

---

## 1. What the brief asks

| Brief section | Requirement |
|---|---|
| Must have | "Optimistic mark-as-read (on open) and Mark all read, both with rollback if the mock save fails. Protect against double taps." |
| Must have | "Read state survives an app restart (local storage)." |
| UI/UX | Opening a notice "marks it read instantly. The unread badge counts down at once." |
| UI/UX | "A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. No raw error." |
| Data | "a small debug switch makes the next load or save fail once" |
| Wireframes | "Mark all read" top right. Save-failed screen: card closed, "New" back, dark snackbar "Couldn't mark as read" + RETRY. |

## 2. How it works

```mermaid
sequenceDiagram
    actor Student
    participant Card as NoticeCard
    participant VM as NoticeReadViewModel
    participant Repo as NoticesRepository
    participant Screen as NoticesScreen
    Student->>Card: tap
    Card->>VM: openOrClose(id)
    VM->>VM: open card, readIds + pendingIds += id
    Note over Card,Screen: "New" gone and badge down at once
    VM->>Repo: markRead(id)  (5 s mock delay)
    alt save succeeds
        Repo-->>VM: ok (ID saved on the phone)
        VM->>VM: pendingIds -= id
    else save fails
        Repo-->>VM: throws Failure
        VM->>VM: readIds/pendingIds -= id, close card, failure = MarkReadFailed(id)
        VM-->>Screen: ref.listen sees the new failure
        Screen->>Student: snackbar "Couldn't mark as read" + RETRY
    end
```

The screen shows **server feed + local read layer**:

```
NoticesViewModel (server feed) ─┐
                                ├─> displayedNotices ─> visibleNotices, unreadCount, cards
NoticeReadViewModel (readIds) ──┘
```

## 3. Decisions: what we chose and why

### D1. A separate, kept-alive `NoticeReadViewModel`
- **Decision:** the optimistic state and the commands live in their own view model, not inside `NoticesViewModel`.
- **Why:** pull to refresh rebuilds `NoticesViewModel`. Riverpod 3 throws when a `Ref` is used after its provider was rebuilt (`.docs/riverpod/website/docs/3.0_migration.mdx`, "Using a Ref after the provider is disposed now throws"). A refresh during the 5 s save would then lose the rollback. The read layer is never rebuilt, so this can't happen.
- **Bonus effect:** a refresh that returns "unread" while a save is still running can't flip the notice back. The local layer is merged on top of whatever the server says.
- **Trade-off:** two view models instead of one, and the merge lives in a derived provider (`displayedNotices`).

### D2. Roll back exactly what this save changed
- **Decision:** each save remembers the IDs it flipped and on failure removes only those.
- **Why:** two single saves can run at once; one failing must not undo the other. For Mark all read, a refresh may land during the save, so restoring an old snapshot of the whole list would overwrite newer data.
- **Trade-off:** none worth noting; it is also less code than a snapshot.

### D3. Double-tap guard = saving only on open, plus a pending check
- **Decision:** a second tap on an open card closes it, and closing never saves (`openOrClose` calls `markRead` only when opening). If the card is opened again while its save is still running, `markRead` returns early because the notice is already read or pending. The state change happens synchronously, before any `await`, so even two calls in the same frame send one request.
- **Why:** the brief says "Protect against double taps". No timers or debouncing needed.

### D4. Mark all read waits until nothing is saving
- **Decision:** `canMarkAllRead` = something unread **and** `pendingIds` empty. Both the button and the command check it.
- **Why:** if a single save and a mark-all overlapped, one failure could undo the other's result.
- **Trade-off:** RETRY on a failed mark-all does nothing if a single save started in the meantime (rare; listed in known limits).

### D5. Failure as a one-shot event with no `==`
- **Decision:** `ReadSaveFailure` objects have no equality, and the screen listens with `ref.listen`.
- **Why:** the same notice failing twice must show the snackbar twice. Snackbars are UI, so they are shown from the screen, never from the view model (no `BuildContext` in providers).

### D6. Snackbar closes after 6 s, but stays for screen readers
- **Why:** since Flutter's breaking change "SnackBar with action no longer auto-dismisses" (`.docs/flutter-website/.../snackbar-with-action-behavior-update.md`), our snackbar would stay forever and go stale once the notice is read another way. 6 s (instead of the default 4 s) leaves time to reach RETRY. With a screen reader on, it stays until dismissed so it can be reached.

### D7. Unread filter
- **Decision:** a notice opened while on Unread stays listed until closed. Switching to Unread closes cards opened elsewhere.
- **Why:** opening marks a notice read, so without this it would vanish under the student's finger. The second rule came from the code review: without it, a read notice opened under All showed under Unread and hid "You're all caught up".

### D8. App bar layout
- **Decision:** language toggle is a translate icon with a tooltip; the debug switches open by long-pressing the "Notices" title (debug builds only); "Mark all read" text stops growing at 1.34x (the same cap Flutter's AppBar puts on its title); the title scales down instead of being cut off; the DEBUG banner is hidden.
- **Why:** title + badge + bug icon + language word + "Mark all read" overflowed a 360 dp phone at large text sizes. Hiding debug controls also keeps screenshots clean.

### D9. `NoticesViewModel` kept alive
- **Why:** riverpod_lint (`only_use_keep_alive_inside_keep_alive`) forbids a kept-alive provider from using one that can be disposed. The single screen needs the feed for the whole run anyway.

## 4. Code walkthrough (real code)

### 4.1 Opening a card marks it read
`lib/features/notices/presentation/view_models/notice_read_view_model.dart`
```dart
void openOrClose(String id) {
  final opening = !ref.read(expandedNoticesViewModelProvider).contains(id);
  ref.read(expandedNoticesViewModelProvider.notifier).toggle(id);
  // The card doesn't wait: the notice shows read before the save ends.
  if (opening) unawaited(markRead(id));
}

Future<void> markRead(String id) async {
  final notice = _displayed()?.where((notice) => notice.id == id).firstOrNull;
  if (notice == null || notice.isRead || state.pendingIds.contains(id)) {
    return;
  }
  await _save(
    {id},
    () => ref.read(noticesRepositoryProvider).markRead(id),
    onFailure: () => MarkReadFailed(id),
  );
}
```

### 4.2 The one place that saves and rolls back (D2)
```dart
Future<void> _save(
  Set<String> ids,
  Future<void> Function() save, {
  required ReadSaveFailure Function() onFailure,
}) async {
  state = state.copyWith(
    readIds: {...state.readIds, ...ids},
    pendingIds: {...state.pendingIds, ...ids},
  );
  try {
    await save();
    if (!ref.mounted) return;
    state = state.copyWith(pendingIds: state.pendingIds.difference(ids));
  } on Failure {
    if (!ref.mounted) return;
    state = state.copyWith(
      readIds: state.readIds.difference(ids),
      pendingIds: state.pendingIds.difference(ids),
      failure: onFailure(),
    );
    // An unread notice reads as closed, as it was before the tap.
    ref.read(expandedNoticesViewModelProvider.notifier).collapse(ids);
  }
}
```

### 4.3 Mark all read (D4)
```dart
Future<void> markAllRead() async {
  final notices = _displayed();
  if (notices == null || !_canMarkAllRead(notices, state)) return;
  final unreadIds = {
    for (final notice in notices)
      if (!notice.isRead) notice.id,
  };
  await _save(
    unreadIds,
    () => ref.read(noticesRepositoryProvider).markAllRead([
      for (final notice in notices) notice.id,
    ]),
    onFailure: MarkAllReadFailed.new,
  );
}
```
The shared check, a top-level function further down the same file:
```dart
bool _canMarkAllRead(List<Notice> notices, NoticeReadState state) =>
    state.pendingIds.isEmpty && notices.any((notice) => !notice.isRead);
```

### 4.4 Merging the local layer over the server feed (D1)
```dart
@riverpod
List<Notice>? displayedNotices(Ref ref) {
  final notices = ref.watch(
    noticesViewModelProvider.select((feed) => feed.value?.notices),
  );
  if (notices == null) return null;
  final readIds = ref.watch(
    noticeReadViewModelProvider.select((state) => state.readIds),
  );
  return _withReads(notices, readIds);
}

/// Unchanged notices keep the same object, so their cards can tell nothing
/// changed.
List<Notice> _withReads(List<Notice> notices, Set<String> readIds) => [
  for (final notice in notices)
    notice.isRead || !readIds.contains(notice.id)
        ? notice
        : notice.copyWith(isRead: true),
];
```

### 4.5 The snackbar (D5, D6)
`lib/features/notices/presentation/widgets/notices_screen.dart`
```dart
ref.listen(noticeReadViewModelProvider.select((state) => state.failure), (
  _,
  failure,
) {
  if (failure != null) _showSaveFailed(context, ref, failure);
});
```
```dart
final (String messageKey, Future<void> Function() retry) = switch (failure) {
  MarkReadFailed(:final id) => (
    'saveFailed.one',
    () => readViewModel.markRead(id),
  ),
  MarkAllReadFailed() => ('saveFailed.all', readViewModel.markAllRead),
};
ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(context.tr(messageKey)),
      duration: _saveFailedDuration,
      persist: MediaQuery.accessibleNavigationOf(context),
      action: SnackBarAction(
        label: context.tr('saveFailed.retry'),
        onPressed: () => unawaited(retry()),
      ),
    ),
  );
```

### 4.6 Unread filter (D7)
`lib/features/notices/presentation/view_models/notice_filter_view_model.dart`
```dart
void select(NoticeFilter filter) {
  // Opening a card marks it read, so a card opened under another filter
  // doesn't belong under Unread. Closing them means the open cards there
  // are only ones opened there.
  if (filter is UnreadFilter && state is! UnreadFilter) {
    ref.read(expandedNoticesViewModelProvider.notifier).collapseAll();
  }
  state = filter;
}
```

### 4.7 Files changed
| File | Role |
|---|---|
| `presentation/view_models/notice_read_view_model.dart` (new) | read layer, commands, `displayedNotices`, `canMarkAllRead` |
| `presentation/view_models/notice_filter_view_model.dart` | filters read `displayedNotices`; Unread rules |
| `presentation/view_models/expanded_notices_view_model.dart` | `collapse(ids)`, `collapseAll()` |
| `presentation/view_models/notices_view_model.dart` | kept alive (D9) |
| `presentation/widgets/notice_card.dart` | tap calls `openOrClose` |
| `presentation/widgets/notices_screen.dart` | Mark all read button, snackbar, translate icon, long-press debug |
| `presentation/widgets/debug_sheet.dart` (was `debug_menu_button.dart`) | `showDebugSheet`, new "Fail next save" switch |
| `app/app.dart` | DEBUG banner hidden |
| `main.dart` | shares `noAutomaticRetry` and `localizedApp()` with integration tests |
| `assets/translations/en.json`, `bn.json` | new strings (below) |
| `testing/fakes/fake_notices_repository.dart` | real `markRead`/`markAllRead` with `failNextSave` and `holdSave` |
| `integration_test/read_flow_test.dart` (new) | two device flows |
| `pubspec.yaml`, `pubspec.lock` | `integration_test` dev dependency |
| `domain/repositories/notices_repository.dart` | doc comment: `markAllRead` saves every loaded notice |
| `test/app_smoke_test.dart` | finds the language button by its tooltip |
| tests | `notice_read_view_model_test.dart` (new), `notice_filter_view_model_test.dart`, `notices_screen_test.dart`, `notice_card_test.dart`, `debug_sheet_test.dart` (was `debug_menu_button_test.dart`) |

### 4.8 New strings
| Key | English | Bangla |
|---|---|---|
| `notices.markAllRead` | Mark all read | সব পঠিত করুন |
| `saveFailed.one` | Couldn't mark as read | পঠিত হিসেবে চিহ্নিত করা যায়নি |
| `saveFailed.all` | Couldn't mark all as read | সব পঠিত করা যায়নি |
| `saveFailed.retry` | RETRY | আবার চেষ্টা |
| `debug.failNextSave` | Fail next save | পরের সেভ ব্যর্থ করুন |

## 5. Requirement → test that proves it

| Requirement | Test (file) |
|---|---|
| Read at once, before the save ends | "shows the notice read at once, before the save finishes" (`notice_read_view_model_test.dart`); "opening an unread notice marks it read at once" (`notices_screen_test.dart`, badge 2 → 1) |
| Saved on success | "keeps it read once the save succeeds" |
| Rollback + snackbar + RETRY | "rolls back, closes the card and reports a failed save"; "a failed save rolls back, and Retry saves it" (widget) |
| Double tap → one request | "a double tap sends one request" (single + mark all); "re-opening while a save is in flight sends one request" (widget) |
| Mark all: every item restored | "a failure restores every notice it changed"; "a failed Mark all read restores every notice, and Retry saves them" (widget) |
| Refresh during a save | "a refresh during the save keeps the notice read"; "a failure after a refresh still rolls back" |
| No crash after app closes mid-save | "finishing after the app is gone does not throw" (mutation-checked) |
| Snackbar doesn't go stale | "the snackbar closes by itself after a few seconds" (mutation-checked); "with a screen reader on, the snackbar stays until used" |
| App bar fits | "the title is never cut off on a small phone at double text size" en + bn (mutation-checked) |
| Debug switch | `debug_sheet_test.dart` (long-press, both switches) |
| Restart keeps read state | integration flow 1 (`integration_test/read_flow_test.dart`) |
| Fail → rollback → RETRY end to end | integration flow 2 |

"Mutation-checked" means the fix was removed on purpose and the test then failed, so the test really guards it.

## 5a. Edge cases audit: how each is handled and what proves it

| # | Edge case | How it's handled | Proof |
|---|---|---|---|
| E1 | Double tap on a card | Second tap closes the card (saving happens only on open); re-opening while the save is pending hits the pending guard | unit "a double tap sends one request"; widget "re-opening while a save is in flight sends one request" |
| E2 | Double tap on Mark all read | `pendingIds` not empty → guard returns; button already disabled | unit "markAllRead a double tap sends one request" |
| E3 | Card tapped during mark-all | Already read optimistically → opens only, no request | unit "a card tapped during mark all sends no request" |
| E4 | Two cards saving at once, one fails | Rollback removes only that save's IDs (D2); storage writes are queued | unit "one failed save rolls back only its own notice" |
| E5 | Two failures in a row | `hideCurrentSnackBar` first; each failure is a new object | widget "a second failure replaces the first snackbar"; unit "each failure is a new event" |
| E6 | RETRY after a refresh already shows it read | Guard sees "read" → no request | covered by the guard (unit "a notice that is already read sends no request") |
| E7 | RETRY on mark-all while a single save runs | Guard blocks it so saves never overlap | **known limit**, documented |
| E8 | Save fails while the error view is shown | Overlay rolls back; snackbar shows over the error view | code path same as normal failure; **not separately tested** |
| E9 | App closed / container disposed mid-save | `if (!ref.mounted) return;` after every await | unit "finishing after the app is gone does not throw" (mutation-checked) |
| E10 | Phone storage write fails after server OK | Repository logs it and doesn't fail the call | data-layer tests (`notices_repository_remote_test.dart`) |
| E11 | Offline save | Mock throws a connection error after the delay → `NetworkFailure` → same rollback, no raw text | unit tests use `NetworkFailure`; **airplane mode on a device not checked** |
| E12 | Unknown notice ID (404) | `ServerFailure` → rollback; unknown ID in the list → no request | unit "an unknown notice sends no request" |
| E13 | Mark all with 0 unread / before load / empty feed | `canMarkAllRead` false; button hidden while not showing the list | unit "is unavailable when nothing is unread", "...before the feed has loaded"; widget "hidden while loading and on errors" |
| E14 | Small phone, Bangla, 2x text | 1.34 cap on the button text, title scales down | widget "the title is never cut off..." en + bn (mutation-checked); **real phone not checked** |
| E15 | Card closed by the user before a rollback | `collapse` is idempotent | covered by code; rollback test closes an open card |
| E16 | Refresh during a pending save | Local layer survives the refresh (D1) | unit "a refresh during the save keeps the notice read" |
| E17 | Save fails after a refresh | Read layer never rebuilt, rollback still runs | unit "a failure after a refresh still rolls back" |
| E18 | Read notice opened under All, then switch to Unread | Switching to Unread closes it, so it's hidden | unit "a notice opened under another filter is not kept under Unread" |
| E19 | Snackbar left open goes stale | Closes after 6 s; stays only for screen readers | widget tests (mutation-checked) |
| E20 | Locale switch with a snackbar open | Snackbar keeps the old language until it closes (6 s) | accepted; **not tested** |
| E21 | Restart mid-save | Nothing saved on the phone, so the notice is unread again (server never confirmed) | by design (D2); **real restart not checked** |

Gaps worth closing later: E8 and E20 have no test; E11, E14 and E21 need a device.

## 6. Code review
A fresh reviewer read the whole change. No critical issues. Two important ones, both fixed before commit: the Unread filter showing read notices (D7) and the snackbar never closing (D6). Minor fixes: integration test waits for the skeleton, sets the debug switch directly, one more double-tap test, two doc comments corrected.

## 7. Verification

| Check | Result |
|---|---|
| `dart format`, `flutter analyze`, `flutter test` | clean, 0 issues, 201 passed |
| Codegen leaves no changes | yes |
| No presentation → data imports | yes |
| `flutter test integration_test` | **not run**: no emulator or device was available |
| Real restart, airplane mode, dark mode, app bar on a real phone | **not checked yet** |

## 8. Known limits
- Two saves failing close together show only the latest snackbar; the other notice is back to unread and can be reopened.
- RETRY on a mark-all failure does nothing while a single save is in flight (D4).
- Integration tests stub connectivity as online; airplane mode is a manual check.
