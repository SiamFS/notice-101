# Bonus features: swipe read/unread with undo, attachment chip

| | |
|---|---|
| Branch | `feature/bonus`, from `main` at `a96cbc6` |
| Status | **Built and merged** (PR #7, merge commit `0469aa9`; commits `cfa5d73`, `2a54f2a`, `d610d44`). |
| Code in this file | Sections 4–8 hold the planned code. Section 9 records what was built and every difference from the plan. |

---

## 1. What the brief asks

| Brief section | Requirement |
|---|---|
| Bonus | "Swipe to mark read or unread with undo." |
| Bonus | "Show an attachment chip when a notice has a link." |
| Bonus | "Category filter chips." Already done on `feature/notices-ui`. |
| Mock API table | Only 4 calls; **no "mark unread" call**. The brief is silent on how unread is saved. |
| Must have | "Read state survives an app restart (local storage)." Unread from a swipe must survive too. |
| Wireframes | Draw neither swipe nor chip, so the look is our choice. |

## 2. Facts checked in the code
- `Notice.link` (`Uri?`) already exists. Mock data links: n_006 `https://example.com/notices/exam-routine.pdf`, n_009 `.../model-test-1-results.pdf`, n_012 `.../exam-hall-guidelines.pdf`.
- `NoticeApiModel._parseLink` uses `Uri.tryParse`, which accepts relative text such as `foo`. That would make a chip that can't open.
- Storage keeps only read IDs (`read_notice_ids`). The mock seeds only read flags. The repository merge is "read if server or saved read".
- `url_launcher` 6.3.2 is in the pub cache. Its README: on Android 11+ `<queries>` entries are needed for `canLaunchUrl` and for `supportsLaunchMode(inAppBrowserView)`. It recommends calling `launchUrl` directly and handling failure. We use neither of those two calls, so no `<queries>` entry is planned; opening a link on a real phone is still a manual check.

## 3. Decisions (each: decision, why, trade-off)

### D1. The attachment chip opens the link (needs `url_launcher`)
- **Why:** a chip that does nothing on tap looks broken. Students expect to open the attached PDF.
- **Trade-off:** one new package (Flutter team, widely used). Recorded in README → Key decisions.

### D2. Undo appears after the save succeeds
- **Decision:** swipe → UI flips at once → save → on success snackbar "Marked as read · UNDO". UNDO is a normal opposite save with its own rollback.
- **Why:** the 5 s save is still running if undo is offered at the swipe. An immediate undo would race its own save and need a per-notice request queue: much more code for a bonus item.
- **Trade-off:** with the 5 s mock delay, UNDO shows about 5 s after the swipe. Goes in README → What I cut.

### D3. Unread is a real save
- **Decision:** new mock route `POST /notices/{id}/unread`; the phone stores unread IDs as well as read ones.
- **Why:** 7 of the 12 mock notices start read. Without a saved "unread", swiping one to unread would come back as read after a restart, breaking the Must have.
- **Trade-off:** a fifth mock route the brief's table doesn't list; noted in README.

### D4. The chip shows without opening the card
- **Why:** "scannable" mood in the brief; the student sees which notices have an attachment at a glance.

### D5. Swipe both directions do the same toggle
- **Why:** simplest to learn: swipe either way flips read/unread. The background label says which way it will go.

### D6. Opening an attachment does not mark the notice read
- **Changed on 2026-12-13:** it now does. See [sample attachments](2026-12-13-sample-attachments.md).
- **Why:** the brief only marks read "on open" of the notice. The brief is silent on attachments, so this is our choice.

### D7. Only absolute http/https links count
- **Why:** anything else (relative text, `javascript:`, `mailto:`) can't open as an attachment or is unsafe to launch.

## 4. Implementation plan

### Commit 1: `feat(notices): show an attachment chip for notices with a link`
| File | Change |
|---|---|
| `data/models/notice_api_model.dart` | `_parseLink` keeps only absolute http/https (D7) |
| `core/links/link_launcher.dart` (new) | launcher provider; tests override it |
| `presentation/widgets/attachment_chip.dart` (new) | ActionChip with file name; snackbar if opening fails |
| `presentation/widgets/notice_card.dart` | chip under the meta line when `link != null` |
| `pubspec.yaml`, translations | `url_launcher`; new strings |

Planned code:
```dart
// data/models/notice_api_model.dart
static Uri? _parseLink(String? raw) {
  final uri = Uri.tryParse(raw?.trim() ?? '');
  final isWeb = uri != null && uri.hasAuthority &&
      (uri.scheme == 'https' || uri.scheme == 'http');
  return isWeb ? uri : null;
}
```
```dart
// core/links/link_launcher.dart
typedef LinkLauncher = Future<bool> Function(Uri link);

@Riverpod(keepAlive: true)
LinkLauncher linkLauncher(Ref ref) => (link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false; // nothing on the phone can open it
  }
};
```

### Commit 2: `feat(notices): add mark unread to the mock API and storage` (test-first)
| File | Change |
|---|---|
| `data/mock/mock_notices_adapter.dart` | `POST /notices/{id}/unread` → `200 {id, is_read: false}`; it's a save, so `failNextSave` applies; seed from both saved sets |
| `data/services/read_state_storage_service.dart` | second key `unread_notice_ids`; writes still queued |
| `data/services/notices_api_client.dart` | `markUnread(id)` |
| `domain/repositories/notices_repository.dart` + `data/repositories/notices_repository_remote.dart` | `markUnread(id)`; merge: saved unread wins |
| `config/dependencies.dart`, `testing/fakes/fake_notices_repository.dart` | wiring, fake |

Planned code:
```dart
// read_state_storage_service.dart
typedef SavedReadState = ({Set<String> read, Set<String> unread});

Future<SavedReadState> savedState();          // never throws, like readIds() today
Future<void> saveRead(Iterable<String> ids);   // add to read, remove from unread
Future<void> saveUnread(Iterable<String> ids); // add to unread, remove from read
```
```dart
// notices_repository_remote.dart, fetch merge
final isRead = !saved.unread.contains(notice.id) &&
    (notice.isRead || saved.read.contains(notice.id));
```

### Commit 3: `feat(notices): swipe to mark read or unread with undo`
| File | Change |
|---|---|
| `presentation/view_models/notice_read_view_model.dart` | `readIds` → `overrides`; `swipe`, `markUnread`; sealed events |
| `presentation/widgets/notices_list.dart` | `Dismissible` per card, springs back |
| `presentation/widgets/notice_card.dart` | semantic action "Mark as read / unread" |
| `presentation/widgets/notices_screen.dart` | snackbars for the new events |

Planned code:
```dart
// NoticeReadState
@Default(<String, bool>{}) Map<String, bool> overrides, // id → isRead, set on this phone
@Default(<String>{}) Set<String> pendingIds,
NoticeReadEvent? event,

// displayed = overrides[id] ?? notice.isRead

sealed class NoticeReadEvent {}
final class MarkReadFailed extends NoticeReadEvent { MarkReadFailed(this.id); final String id; }
final class MarkUnreadFailed extends NoticeReadEvent { MarkUnreadFailed(this.id); final String id; }
final class MarkAllReadFailed extends NoticeReadEvent {}
final class SwipeSaved extends NoticeReadEvent {         // offers UNDO (D2)
  SwipeSaved(this.id, {required this.isRead});
  final String id;
  final bool isRead;
}

Future<void> swipe(String id);      // unread → markRead, read → markUnread, then SwipeSaved
Future<void> markUnread(String id); // same guard + rollback rules as markRead
```
```dart
// notices_list.dart
Dismissible(
  key: ValueKey('swipe-${notice.id}'),
  confirmDismiss: (_) async {
    unawaited(ref.read(noticeReadViewModelProvider.notifier).swipe(notice.id));
    return false; // the card springs back; it never leaves the list
  },
  background: SwipeBackground(isRead: notice.isRead),
  child: NoticeCard(notice: notice, serverTime: feed.serverTime),
)
```
Rollback rule: before a save, remember `previous = overrides[id]` (may be absent). On failure, put exactly that back. Safe because the pending guard allows one save per notice at a time.

## 5. Scenarios
1. Notice with a link shows a chip ("exam-routine.pdf"). Tap → browser/PDF app opens; the card doesn't toggle.
2. No link or a bad link → no chip.
3. Nothing can open the link → snackbar "Couldn't open the attachment".
4. Swipe an unread notice → read at once, badges drop; after success "Marked as read · UNDO"; UNDO → unread again (normal save).
5. Swipe a read notice → unread at once, "New" back, badge up, an open card closes; after success "Marked as unread · UNDO".
6. Swipe save fails → old state back + "Couldn't mark as read/unread · RETRY".
7. Restart after a swipe keeps the swiped state, including a notice that starts read in the mock data and was swiped to unread.
8. Under Unread: swiping read makes it leave; UNDO brings it back; last one gone → "You're all caught up".
9. Mark all read after swiping some unread → all read, both saved sets updated.
10. Bangla and dark mode: chip, swipe labels, snackbars.

## 6. Edge cases audit (each: handling, then proof)

| # | Edge case | How it's handled | Proof |
|---|---|---|---|
| E1 | Swipe while that notice is saving | pending guard → no-op; card springs back | unit |
| E2 | Swipe during mark-all | every notice pending → no-op | unit |
| E3 | UNDO after a refresh already changed the state | normal command; already in target state → nothing sent | unit |
| E4 | Mark all while a swipe is saving | blocked: `canMarkAllRead` needs nothing pending | unit |
| E5 | Swipe and tap at the same time | gesture arena: only one wins | manual (device) |
| E6 | Link relative, `javascript:`, `mailto:`, empty, spaces only | dropped in the data layer → no chip | unit (each shape) |
| E7 | Chip tapped twice quickly | opens twice; OS brings the same app forward; harmless | accepted |
| E8 | Saved unread ID not in the mock data | ignored by the mock and the merge | unit |
| E9 | Old install with only `read_notice_ids` | unread starts empty; nothing lost | unit |
| E10 | Screen reader on | semantic action replaces swipe; snackbars stay until dismissed | widget |
| E11 | Long file name | ellipsis inside the chip; no overflow at 360 dp / 2x text, en + bn | widget |
| E12 | UNDO tapped after the notice disappeared in a refresh | command finds no notice → no-op | unit |
| E13 | Undo snackbar shown while a failure snackbar is up (or the reverse) | the newer replaces the older (`hideCurrentSnackBar`); the failed notice is already rolled back | widget; known limit (same as two failures) |
| E14 | Swipe to unread while the card is open | card closes (an unread notice reads as closed) | unit |
| E15 | Swipe to unread under Unread on a card opened there | it stays listed (now unread) | unit |
| E16 | Swipe during loading or on the error view | no cards on screen → nothing to swipe | by construction |
| E17 | Swipe during pull to refresh | list keys are notice IDs, so the right card is swiped; local overrides survive the refresh | unit (refresh during pending swipe) |
| E18 | Offline swipe | save fails after the delay → rollback + RETRY | unit (NetworkFailure) |
| E19 | Mark all read success | saves every ID as read and clears them from saved unread | unit (storage + repository) |
| E20 | Restart right after a swipe, before the save finished | nothing saved → old state after restart (server never confirmed) | by design; manual check |
| E21 | Opening the attachment while offline | the browser shows its own offline page; not our error | accepted, manual |
| E22 | Chip inside a collapsed card vs an open card | same chip in both; tapping it never toggles the card | widget |
| E23 | Integration tests | `setUp` clears both saved keys so each flow starts clean | integration |

## 7. Audit
- **Brief:** Bonus work; the code for every Must have item is on `main` (device checks such as real restart and airplane mode are still pending), so this is in scope. The extra mock route (D3) is needed for "swipe… unread"; the brief is silent, recorded in README.
- **Layers:** `url_launcher` only in `core/links/`; presentation uses the provider; no presentation → data import. `architecture_test.dart` must stay green.
- **Architecture:** swipe decisions live in the view model, the widget only routes the gesture; each command owns its pending state and guard; state stays freezed.
- **Risks:**
  - The `readIds` → `overrides` refactor touches proven code. All 22 `NoticeReadViewModel` tests and the 12 filter view-model tests must keep passing.
  - `Dismissible` next to pull to refresh and the card's tap needs a device check.
  - Mock delay 5 s makes undo feel slow (D2 trade-off).
- **New strings:** Mark as read, Mark as unread, Marked as read, Marked as unread, Couldn't mark as unread, UNDO, Attachment, Couldn't open the attachment.
- **Tests:**
  - Data: link parsing per shape; mock unread route incl. `failNextSave`; storage moves IDs between sets and reads the old key; repository merge with saved unread winning.
  - View model: swipe both ways; rollback restores the exact previous value; guards E1, E2, E4; `SwipeSaved` only after success; UNDO; E12, E14, E15, E17.
  - Widget: chip opens via the fake launcher; failed open → snackbar; swipe shows UNDO; semantic action; E11 at 360 dp en/bn 2x; E13.
  - Integration: extend the restart flow with "swipe a read notice to unread → restart → still unread".
  - Manual on a device: link really opens; swipe feels right next to pull to refresh and tap (E5).

## 8. Optimization
- Swipe background is built only while swiping; the chip subtree is const when there's no link.
- `displayed` keeps reusing unchanged `Notice` objects, so cards don't rebuild needlessly.
- One new package; one new provider (link launcher).

## 9. As built (checked against the working tree, 2026-12-10)

### Differences from the plan
| Plan | Built | Why |
|---|---|---|
| `_parseLink` uses `uri.hasAuthority` | uses `uri.host.isNotEmpty` | `https://` alone has an authority but no host; it must give no chip (tested) |
| `LinkLauncher` closure inside the provider | top-level `openInExternalApp`, returned by `linkLauncher` | the same code, easier to read and to name in a test |
| Chip "under the meta line" inside the card | its own row under the tappable part of the card, lined up with the title | the card is one `MergeSemantics` node; inside it the chip's button would be merged away from screen readers. Outside the `InkWell`, a chip tap can never toggle the card |
| File name worked out in the widget | `Notice.attachmentName` in the domain | the rule that text logic lives in the domain; host as fallback |
| `readIds()` / `addIds()` kept beside the new calls | replaced by `savedState()`, `saveRead()`, `saveUnread()`; `key` renamed `readKey` | one way to read and write; `unreadKey` added |
| Storage writes in any order | removes from the other set first, then adds | a failure half way leaves the id in neither set and the server decides |
| `failure` state field, `ReadSaveFailure` | `event`, `NoticeReadEvent` | a saved swipe (Undo offer) is not a failure |
| `_showSaveFailed` | `_showReadEvent` with message, action label and action per event | one snackbar path for Retry and Undo |

### Files
- New: `lib/core/links/link_launcher.dart` (+ `.g.dart`), `presentation/widgets/attachment_chip.dart`, `presentation/widgets/swipe_background.dart`.
- Changed: `notice.dart`, `notice_api_model.dart`, `mock_notices_adapter.dart`, `read_state_storage_service.dart`, `notices_api_client.dart`, `notices_repository.dart`, `notices_repository_remote.dart`, `config/dependencies.dart`, `notice_read_view_model.dart` (+ generated), `notice_card.dart`, `notices_list.dart`, `notices_screen.dart`, both translation files, `pubspec.yaml` / `pubspec.lock` (`url_launcher: ^6.3.3`), `testing/fakes/fake_notices_repository.dart`, the matching tests, `integration_test/read_flow_test.dart`.

### Key code (as built)
`lib/features/notices/presentation/view_models/notice_read_view_model.dart`:
```dart
  Future<void> swipe(String id) async {
    final notice = _notice(id);
    if (notice == null) return;
    final isRead = !notice.isRead;
    if (await _setOne(id, isRead: isRead) && ref.mounted) {
      state = state.copyWith(event: SwipeSaved(id, isRead: isRead));
    }
  }
```
```dart
    } on Failure {
      if (!ref.mounted) return false;
      state = state.copyWith(
        overrides: {
          for (final MapEntry(:key, :value) in state.overrides.entries)
            if (!ids.contains(key)) key: value,
          for (final MapEntry(:key, :value) in before.entries) key: ?value,
        },
        pendingIds: state.pendingIds.difference(ids),
        event: onFailure(),
      );
      if (isRead) _collapse(ids);
      return false;
    }
```
`lib/features/notices/presentation/widgets/notices_list.dart`:
```dart
                  confirmDismiss: (_) async {
                    unawaited(
                      ref
                          .read(noticeReadViewModelProvider.notifier)
                          .swipe(notice.id),
                    );
                    return false;
                  },
```

### Strings added (en / bn)
| Key | English | Bangla |
|---|---|---|
| attachment.open | Open attachment | সংযুক্তি খুলুন |
| attachment.openFailed | Couldn't open the attachment | সংযুক্তি খোলা যায়নি |
| notice.markRead | Mark as read | পঠিত হিসেবে চিহ্নিত করুন |
| notice.markUnread | Mark as unread | অপঠিত হিসেবে চিহ্নিত করুন |
| saveFailed.unread | Couldn't mark as unread | অপঠিত হিসেবে চিহ্নিত করা যায়নি |
| swiped.read | Marked as read | পঠিত হিসেবে চিহ্নিত হয়েছে |
| swiped.unread | Marked as unread | অপঠিত হিসেবে চিহ্নিত হয়েছে |
| swiped.undo | UNDO | ফিরিয়ে নিন |

### Requirement / edge case → test
| Item | Test |
|---|---|
| Link shapes (E6) | `notice_api_model_test`: http kept, relative / javascript / mailto / file / `https://` dropped |
| File name | `notice_test` → `attachmentName` group |
| Chip shows, opens, doesn't toggle (E22), failure snackbar, own semantics node, long name at 2× en/bn (E11) | `notice_card_test` → `attachment chip` group |
| Unread route, seeding from both sets, unknown id ignored (E8), failNextSave | `mock_notices_adapter_test` |
| Sets move both ways, old install (E9), concurrent saves, corrupt key | `read_state_storage_service_test` |
| Merge (saved unread wins), markUnread saves only after the server, mark all clears saved unread (E19) | `notices_repository_remote_test` |
| Restart keeps a swiped unread (scenario 7) | `dependencies_test` + integration flow (not run, no device) |
| markUnread: at once, closes card (E14), rollback to exact previous, guards, refresh during save (E17), Unread filter (E15) | `notice_read_view_model_test` → `markUnread` |
| swipe: Undo only after success (D2), failure → Retry, Undo, E1, E2, E3, E12, mark all after swipe, disposed container | `notice_read_view_model_test` → `swipe` |
| Swipe UI both ways, card stays, Undo, Undo waits, Retry, Unread filter, semantic action (E10) | `notices_screen_test` → `swiping` |

Mutation checks run: dropping the unread seed, letting the card be dismissed, and emitting Undo before the save each fail at least one test.

### Verification (working tree)
- `dart format` clean; build_runner rebuilt; `flutter analyze` 0 issues; `flutter test` 253 passed.
- No presentation → data imports; en/bn keys match (40).
- Code review: no important issues found.

### Not verified / known limits
- No device: links really opening, swipe next to pull to refresh and tap (E5), the integration flows, dark mode look of the swipe background.
- Opening a card while its own unread save is pending opens it but leaves it unread (the mark-read is skipped because the save is pending). Consistent state, slightly odd; found in review, accepted.
- Undo shows about 5 s after a swipe (D2), and a newer snackbar replaces an older one (E13).
