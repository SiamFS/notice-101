# App bar header: one unread badge, a clear language button, a calm language switch

| | |
|---|---|
| Branch | `fix/app-bar-header` (named `fix/single-unread-badge` until Part 2), from `main` at `0469aa9` (PR #7 merged) |
| Status | Merged in [#8](https://github.com/SiamFS/notice-101/pull/8). Commits `2731fbf`, `dba4aee`, `b7edbb9`. |
| Parts | 1: one unread badge. 2: language button shows its target. 3: fade on language switch. |

---

# Part 1: one unread badge: remove the badge beside the title

| | |
|---|---|
| Branch | `fix/single-unread-badge`, from `main` at `0469aa9` (PR #7 merged) |
| Status | **Committed** as `2731fbf` on `fix/app-bar-header` (renamed from `fix/single-unread-badge`). Merged in PR #8. |

---

## 1. What the brief says (re-checked 2026-12-11, all 4 pages incl. wireframes)

| Brief section | What it says | App today |
|---|---|---|
| Screens wireframes (p.1) | Header: "Notices" left, "Mark all read" right. | Adds a translate icon and a badge beside the title. |
| Must have | "List with All / Unread filter chips and **an** unread count badge." | Two badges: beside the title and on the Unread chip. |
| UI/UX | "The unread badge counts down at once." | Both count down. |
| Stack and rules | "Bangla and English with easy_localization." Silent on how to switch. | Translate icon; first launch follows the phone. |
| Bonus | Category filter chips. | All, Unread, Exams, Classes, General. Wireframe omits General. |
| States wireframes (p.2) | Header "Notices" only while loading / empty / error. | Matches. |

## 2. Decisions

**D1. Keep the translate icon**.
- Why: Bangla is required (Stack and rules), so reviewers will check it. One tap shows it; changing the phone's language takes ~20 s and is easy to miss. It is the control for a required feature, not a new feature. The app already starts in the phone's language and remembers the choice (easy_localization `saveLocale`, default on).
- Trade-off: the header differs from the wireframe by one icon. README → Key decisions says why.
- Rejected: follow the phone's language only (needed `saveLocale: false` plus a `didChangeLocales` observer, because Android keeps the app running on a language change and easy_localization reads the locale once; more code, harder to check).

**D2. Remove the badge beside the title; keep the one on the Unread chip.**
- Why: the brief asks for *an* unread count badge, the wireframe draws none beside the title, and the chip badge sits next to the filter it counts. Nothing in the brief supports a second one.
- Trade-off: when the user scrolls, the chips (and the count) scroll away. The list is 12 items and the chips are at the top, so the count is one flick away.

**D3. Keep the General chip.** Category chips are a Bonus item; without General, the `general` notices (4 of 12) can't be filtered by category. README notes the wireframe omits it.

## 3. Implementation plan (files in order)

1. `lib/features/notices/presentation/widgets/notices_screen.dart`
   - `_Title`: remove the `showUnreadCount` field, the `unreadCountProvider` watch, the `Row` and the `UnreadBadge`. Keep the `FittedBox` (Bangla at 2× text still needs it beside the icon and Mark all read) and the debug long-press. Stays a `ConsumerWidget` (it reads `debugSwitchesProvider`).
   - `AppBar(title: const _Title())`.
   - `showsList` stays: it still hides Mark all read during loading and errors.
   - Remove the `unread_badge.dart` import if nothing else in the file uses it.
   - Fix the `_Title` doc comment ("…and the unread count beside it").
2. `test/features/notices/presentation/widgets/notices_screen_test.dart` (section 6).
3. Update the rules file and the UX design document.
4. README (on `docs/readme`, after merging `main` into it): Key decisions: one badge on the Unread chip; translate icon not in the wireframe and why; General chip not in the wireframe and why.

Planned `_Title`:

```dart
/// "Notices". In debug builds a long press opens the debug switches.
class _Title extends ConsumerWidget {
  const _Title();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shrinks rather than cutting the title off when the actions leave
    // little room: a small phone with large text, or Bangla.
    final title = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(context.tr('notices.title')),
    );
    if (!kDebugMode) return title;
    // A hidden way in, so nothing debug-only shows on screen or in
    // screenshots.
    return GestureDetector(
      onLongPress: () =>
          showDebugSheet(context, ref.read(debugSwitchesProvider)),
      child: title,
    );
  }
}
```

## 4. Scenarios (expected results)

1. Launch, list loaded → header "Notices", translate icon, "Mark all read"; no number beside the title; Unread chip shows the count.
2. Open an unread notice → chip badge counts down at once.
3. Save fails → chip badge goes back up; snackbar + RETRY.
4. Mark all read → chip badge disappears (0 is hidden).
5. Mark all read fails → chip badge back to the full count.
6. Swipe read / unread, Undo → chip badge follows.
7. Unread chip selected → badge inverts colours (`onPrimary`), still readable.
8. Loading / empty / error → header "Notices" + icon only (unchanged).
9. Bangla → chip badge in Bangla digits; title "বিজ্ঞপ্তি" not cut off at 2× text on 360 dp.
10. Dark mode → chip badge uses theme colours.
11. Debug build: long-press "Notices" opens the debug sheet.
12. Restart → count on the chip matches the stored read state.

## 5. Edge cases

| Case | Handling |
|---|---|
| Count 0 | `UnreadBadge` returns `SizedBox.shrink()` (unchanged). |
| Count ≥ 10 / ≥ 100 | Pill grows with the text; chips `Wrap`, no overflow (12 notices max in data). |
| Chips scrolled off screen | Count not visible until scrolled back (D2 trade-off). |
| Screen readers | Chip badge keeps its "N unread" semantics label; the title now reads just "Notices". |
| Bangla at 2× text, 360 dp | More room now; existing "title never cut off" tests cover it. |
| Rapid reads | Only the chip badge rebuilds; app bar no longer watches the count. |

## 6. Audit

- Brief: Must have "an unread count badge" → still one, on the Unread chip; UI/UX "badge counts down at once" → existing optimistic tests now assert the chip badge.
- Layers: no imports added. Text: no strings added or removed (`badge.unread` still used by the chip). Theme: no colours changed.
- Scope: removes one extra; adds nothing.
- Risk: tests that count the number twice (title + chip). Grep found seven in `notices_screen_test.dart`: lines 93, 126, 278, 313, 318, 344, 552. Each becomes one match **inside the Unread chip** (a `badgeOnUnreadChip(text)` finder helper), so they still prove the countdown and stop matching numbers elsewhere. Lines 289, 343, 447 count cards or "New" labels and stay.

| Requirement / edge case | Test |
|---|---|
| No badge beside the title (1) | widget: no `UnreadBadge` under `AppBar` |
| Count on the Unread chip (1) | widget: `'shows every notice and the unread count by the title'` → renamed `'…the unread count on the Unread chip'`, expects one "2", inside the Unread chip |
| Bangla digits (9) | widget: `'switching to Bangla translates chips and counts'` → one "২" |
| Badge semantics (screen readers) | widget (new): the chip badge's semantics label is "2 unread" (closes the "no test" gap in ux-design.md line 236) |
| Countdown, rollback, mark-all, swipe (2–6) | existing tests; check they don't rely on the title badge |
| Title not cut off (9) | existing loop at test line 500 |
| 7, 10, 11, 12 | manual on the emulator (selected-chip colours, dark mode, debug sheet, restart) |

## 7. Optimization

- The app bar stops watching `unreadCountProvider`: it no longer rebuilds on every read, swipe or rollback.
- Code shrinks (`Row`, badge, field and parameter removed); `_Title` gets a `const` constructor.

## 8. Commit

`fix(notices): keep only the unread badge on the Unread chip`

Body: the brief asks for one unread count badge and the wireframe draws none beside the title; the chip badge sits next to the filter it counts. The app bar no longer rebuilds on every read.

Then: PR into `main` → after merge, merge `main` into `docs/readme` and update the README (section 3 step 4).

## 9. Verification

Run on 2026-12-11 on `fix/single-unread-badge`:
- `dart format .`: 0 changed. `build_runner`: no diff. `flutter analyze`: no issues. `flutter test`: **255 passed** (253 + 2 new). No `presentation → data` imports.
- Emulator (`kraftize_phone`, debug build): title shows "Notices" with no badge; Unread chip shows the count; selected Unread chip inverts the badge (scenario 7); dark mode correct (10); long-press on the title opens the debug sheet (11).
- Not re-checked by hand: restart (12), covered by `dependencies_test.dart` and integration test 1.

## 10. As built (differences from the plan, checked against the code)

- `_Title` doc comment reads: "Notices". The unread count lives on the Unread chip only, next to the filter it counts. The debug long-press comment stayed as it was.
- Also removed two imports that became unused: `core/theme/app_spacing.dart` and `view_models/notice_filter_view_model.dart` (the plan named only `unread_badge.dart`).
- Test helper is `expectUnreadCount(count, {chipLabel})`, not a finder: it asserts the number shows **once** on screen **and** inside the Unread chip. Line 580 (`'3'` after swiping a read notice unread) also used it; the plan's grep list missed it.
- The semantics test checks the chip's merged node: `tester.getSemantics(chip('Unread')).label == 'Unread\n2 unread'`. `find.bySemanticsLabel('2 unread')` found nothing, because `ChoiceChip` merges its children into one node.

---

# Part 2: the language button shows the language it switches to

| | |
|---|---|
| Status | **Committed** as `dba4aee` on `fix/app-bar-header`. Merged in PR #8. |

## P2.1 Problem and brief

- Today the button is the same translate icon in both languages; only the tooltip (seen on long-press) says what it does.
- Brief: "Bangla and English with easy_localization. No hard-coded user text." Silent on the control's look. The wireframe draws no language control (D1 in Part 1 keeps one anyway).

## P2.2 Decisions

**D4. Show the target language as a short label: `বাং` while in English, `EN` while in Bangla.**
- Why: the user sees what a tap will do without long-pressing; the language name is written in its own script, so a Bangla reader spots `বাং` even on an English screen.
- Trade-off: a word instead of an icon, so its width differs slightly by language. Both labels are ~2–3 characters, about the icon's 24 dp, so "Mark all read" still fits on 360 dp (the reason we picked an icon on 2026-12-10). Proven by the existing "title never cut off at 2× text" tests in both languages.
- Rejected: icon + label (wider, squeezes the Bangla title at 2× text); current language (often misread as the target).

**D5. The labels live in the translation files** (`language.switchLabel`: en `"বাং"`, bn `"EN"`), not in code. No hard-coded user text. Each file holds the *other* language's short name.

**D6. Same button shape: an `IconButton` with a `Text` as its icon.**
- Why: keeps the 48 dp tap target, the tooltip, the ripple and the app bar's spacing exactly as now; only the glyph changes.
- Screen readers: the tooltip already gives the full phrase ("Switch to Bangla" / "ইংরেজিতে দেখুন"), so the short label is wrapped in `ExcludeSemantics` and not read twice.
- Large text: the label is clamped with `MediaQuery.withClampedTextScaling(maxScaleFactor: _maxActionsTextScale)`, the same cap "Mark all read" already uses, so it can't push the title off at 2×.
- Style: `textTheme.labelLarge` bold, colour from the theme (`IconButton`'s default foreground), no literal colours.

## P2.3 Implementation plan

1. `assets/translations/en.json` / `bn.json`: add `language.switchLabel`.
2. `notices_screen.dart` `_LanguageButton`: `icon:` becomes the clamped, semantics-excluded `Text(context.tr('language.switchLabel'))`; doc comment updated ("Shows the language a tap switches to, …").
3. Tests in `notices_screen_test.dart` (P2.5).
4. Branch: rename `fix/single-unread-badge` → `fix/app-bar-header` (local, never pushed) since it now holds two app bar fixes. Two commits.
5. Update the rules file and the UX design document. README (on `docs/readme`): Bangla row "Tap `বাং` in the app bar"; key decision updated.

Planned code:

```dart
/// Shows the language a tap switches to, written in that language
/// ("বাং" or "EN"), so its job is clear without the tooltip.
class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale == AppLocales.bangla;
    return IconButton(
      tooltip: context.tr('language.tooltip'),
      // The tooltip already reads the full phrase to screen readers.
      icon: ExcludeSemantics(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxActionsTextScale,
          child: Text(
            context.tr('language.switchLabel'),
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      onPressed: () =>
          context.setLocale(isBangla ? AppLocales.english : AppLocales.bangla),
    );
  }
}
```

## P2.4 Scenarios

1. English → button shows `বাং`; tap → whole app in Bangla, button shows `EN`.
2. Bangla → tap `EN` → English, button shows `বাং`.
3. Restart → language kept (easy_localization saves it), button matches.
4. First launch on a Bangla phone → Bangla, button `EN`.
5. Loading / empty / error → button visible with the right label (it shows in every state, as today).
6. An open card stays open after switching (existing test).
7. Dark mode → label uses the theme's foreground colour.
8. Screen reader → hears "Switch to Bangla" / "ইংরেজিতে দেখুন", button role, not the short label.
9. 2× text on 360 dp, both languages → title not cut off, Mark all read fits.

## P2.5 Edge cases and tests

| Case | Handling | Test |
|---|---|---|
| Label per language (1, 2) | from translations | widget (new): English shows `বাং`; tap it → title `বিজ্ঞপ্তি`, button `EN`; tap `EN` → `Notices`, `বাং` |
| Double tap during switch | `setLocale` to the same target twice is harmless | covered by the test above tapping twice in sequence |
| Screen reader (8) | `ExcludeSemantics` + tooltip | widget (new): the button's semantics label is "Switch to Bangla", and the short label isn't a separate node |
| 2× text (9) | clamped like Mark all read | existing loop "title is never cut off ... en / bn" |
| Missing key | `translations_test.dart` keeps en/bn keys equal | existing |
| Restart (3) | easy_localization `saveLocale` | manual on the emulator |
| Dark mode (7) | theme colour | manual on the emulator |

## P2.6 Audit

- Brief: Bangla + English with easy_localization, no hard-coded text → labels in JSON. Wireframe silence on the control → recorded as a key decision.
- Layers hold. Theme (no literal colours or sizes beyond the shared text-scale cap), translation keys match.
- Risk: the label's width at 1.34× in Bangla mode (`EN`) next to `সব পঠিত করুন`. The existing 2× tests fail on overflow, so a regression can't pass CI.

## P2.7 Optimization

- No new providers or rebuilds; `_LanguageButton` already rebuilds on locale change only.
- One `const` lost (the `Icon`), one widget subtree added; negligible.

## P2.8 Commit

`feat(l10n): show the target language on the language button`

## P2.9 Verification and as built

Run 2026-12-11 on `fix/app-bar-header`: format 0 changed, build_runner no diff, analyze no issues, **257 tests passed** (255 + 2 new), no `presentation → data` imports, en/bn keys equal (`translations_test.dart`).

Emulator (`kraftize_phone`, fresh debug build): English shows `বাং`; tap → all Bangla with `EN`; dark mode in Bangla correct; force-stop and relaunch → still Bangla with `EN` (scenario 3). Emulator switched back to English afterwards.

Differences from the plan:
- The screen-reader test checks the button's semantics **tooltip** (`node.tooltip == 'Switch to Bangla'`) and an empty label. Flutter exposes an `IconButton` tooltip as the node's tooltip, not its label; the plan assumed label. An empty label proves the short `বাং` is not read.
- `dart format` reflowed the `Theme.of(context).textTheme.labelLarge` line; same code.

---

# Part 3: animate the language switch

| | |
|---|---|
| Status | **Committed** as `b7edbb9` on `fix/app-bar-header`. Each of the 3 commits passes format, codegen, analyze and test on its own; 3 integration tests pass on the emulator. Merged in PR #8. |

## P3.1 Today

Tapping `বাং` / `EN` swaps every string in one frame: the screen jumps from English to Bangla with no transition, and the button label snaps.

Brief: silent on animation. "Mood: Calm, clear and scannable" (Design direction) is the reason for a soft transition rather than none or a flashy one.

## P3.2 Decisions

**D7. The screen fades in after the language changes (opacity 0 → 1, 200 ms, `Curves.easeOut`).**
- How: a small `LocaleFadeIn` widget wraps the `Scaffold` in `NoticesScreen`. In `didChangeDependencies` it compares `context.locale` with the last one it saw; on a change it runs `controller.forward(from: 0)`. Its child is a `FadeTransition`.
- Why this shape:
  - **State survives.** The tree keeps the same widgets and keys, so open cards, scroll position, filter and a showing snackbar all stay. (A keyed `AnimatedSwitcher` around the body would build a second list and throw away every card's state; rejected.)
  - **Cheap.** `FadeTransition` only changes a layer's opacity each frame. No widget rebuilds while it runs, no `setState`, no new providers. The list itself is laid out once, for the new language.
  - **Decoupled.** It reacts to any locale change (the button, tests, a future caller) with no callback plumbing between the app bar and the screen.
- Trade-off: the new text fades in; the old text doesn't fade out first. A fade-out → switch → fade-in "dip" looks a touch smoother but delays the switch by ~120 ms and needs the button to call into the screen's state. Rejected for the extra plumbing and delay.
- 200 ms matches the card's expand animation (`notice_card.dart` `_animationDuration`), so motion feels consistent.

**D8. The button label cross-fades with a small scale (`AnimatedSwitcher`, 200 ms, `FadeTransition` + `ScaleTransition` from 0.8).**
- Keyed by the label text, so only the ~24 dp label animates. Two tiny `Text`s exist for 200 ms; nothing else rebuilds.

**D9. Respect "Remove animations".** If `MediaQuery.disableAnimationsOf(context)` is true, both skip straight to the end (fade not started; switcher duration zero). Accessibility setting on Android ("Remove animations").

**D10. One shared duration constant** `_localeSwitchDuration = Duration(milliseconds: 200)` per file where used (no motion tokens exist in `core/theme`; adding a theme extension for one value would be heavier than the problem).

## P3.3 Implementation plan

1. `lib/features/notices/presentation/widgets/locale_fade_in.dart` (new, one widget per file): `LocaleFadeIn` StatefulWidget with `SingleTickerProviderStateMixin`; controller starts at `value: 1`; `didChangeDependencies` → compare `context.locale`; skip on first build and when animations are disabled; dispose the controller.
2. `notices_screen.dart`: `return LocaleFadeIn(child: Scaffold(...))`; `_LanguageButton` wraps its label in `AnimatedSwitcher` keyed by the label.
3. Tests (P3.5).

Planned code:

```dart
/// Fades the screen in when the language changes, so the switch reads as
/// one calm step instead of a jump. Opacity only: nothing below rebuilds
/// while it runs, and open cards and scroll position stay.
class LocaleFadeIn extends StatefulWidget {
  const LocaleFadeIn({super.key, required this.child});
  final Widget child;
  @override
  State<LocaleFadeIn> createState() => _LocaleFadeInState();
}

class _LocaleFadeInState extends State<LocaleFadeIn>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );
  late final _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale;
    final changed = _locale != null && _locale != locale;
    _locale = locale;
    if (changed && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
```

## P3.4 Scenarios

1. English → tap `বাং` → screen fades in in Bangla over 200 ms; label `বাং` cross-fades to `EN`.
2. Bangla → tap `EN` → same, back to English.
3. A card is open → it stays open and in place through the fade.
4. Scrolled down → scroll position kept.
5. Unread filter selected → kept.
6. Snackbar showing (e.g. save failed) → it fades with the screen and keeps its Retry.
7. Switch during the 5 s skeleton → skeleton fades in (no text; title changes).
8. Switch on the empty / error view → fades in with the new text; Retry still works.
9. Save in flight while switching → unaffected (view models untouched).
10. "Remove animations" on → instant switch, no fade.
11. App start → no fade (first locale is not a change).
12. Dark mode → same.

## P3.5 Edge cases and tests

| Case | Handling | Test |
|---|---|---|
| Fade runs on switch (1) | `forward(from: 0)` | widget (new): after tap + `pump(100 ms)`, the `LocaleFadeIn`'s `FadeTransition` opacity is between 0 and 1; after `pumpAndSettle`, 1 |
| No fade at start (11) | `_locale == null` on first build | widget (new): right after the first frame, opacity is 1 |
| Remove animations (10) | `disableAnimationsOf` | widget (new): with `MediaQueryData(disableAnimations: true)`, opacity is 1 right after the tap |
| Rapid double tap (two switches within 200 ms) | each `forward(from: 0)` restarts; final language = after the second tap | widget (new): two taps 50 ms apart → English again, opacity reaches 1 |
| Open card survives (3) | same tree, no keys changed | existing `notice_card_test` "an open card stays open after switching language" + widget (new) on the screen: open a card, switch, body still visible |
| Label cross-fade (D8) | `AnimatedSwitcher` | covered by the Part 2 button test (ends on the right label after `pumpAndSettle`) |
| Dispose during fade | controller and curve disposed | framework asserts on leaked tickers in every widget test |
| Perf: no rebuilds during the fade | `FadeTransition` | manual: Flutter DevTools rebuild counts on the emulator (not provable in a widget test; stated as manual) |

## P3.6 Audit

- Layers: a presentation widget only; no new imports outside `core/` and `material_ui`.
- "No logic in widgets": this is pure animation, which the architecture allows in widgets.
- Theme: no colours or spacing; durations are motion, not spacing.
- Text: no new strings.
- Brief: supports "Calm" (Design direction); adds no feature.
- Risk: `context.locale` read in `didChangeDependencies` — it comes from an inherited widget, so this is where it belongs. Tests that use `switchLocale` + `pumpAndSettle` keep passing since the fade settles.

## P3.7 Optimization

- Opacity-only animation on one layer; no rebuilds per frame; no `RepaintBoundary` needed (the whole screen repaints once per frame anyway during a fade, ~12 frames).
- No `AnimatedSwitcher` on the list (would double the tree and drop state).
- `SingleTickerProviderStateMixin`, one controller; disposed.
- Disabled-animations path does no work at all.

## P3.8 Commits

1. (Part 2, built) `feat(l10n): show the target language on the language button`
2. `feat(l10n): fade the screen in when the language changes`

## P3.9 Verification and as built

Run 2026-12-11 on `fix/app-bar-header`: format 0 changed, build_runner no diff, analyze no issues, **264 tests passed** (257 + 7 new), **3 integration tests passed on the emulator**, no `presentation → data` imports.

Emulator: frame bursts (on-device `screencap` right after the tap) in light and dark show the fade mid-way; an open card stays open through it.

Differences from the plan, checked against the code:
- **Bug found on the emulator, fixed:** the first burst showed the screen fading in from **black** in light mode, because a `FadeTransition` at opacity 0 shows the window behind the app. `LocaleFadeIn` now paints `Theme.of(context).scaffoldBackgroundColor` in a `ColoredBox` behind the fade. Test: "fades from the page colour, not the black window behind".
- **"No rebuilds during the fade" is now a widget test**, not a manual DevTools check: a child's build count stays the same over four 40 ms frames after the switch. It guards against designs that rebuild the screen (a keyed `AnimatedSwitcher`), not against every possible regression.
- The reduce-motion test was checked by mutation: removing the `disableAnimationsOf` check makes it fail.
- The screen-level test for an open card checks the Bangla body text (the fake notices share one Bangla title).
- `_labelSwitchDuration` lives in `notices_screen.dart`, `_fadeDuration` in `locale_fade_in.dart`, both 200 ms (D10).
