# Notice 101: UX design

How the screen looks and behaves, and why. Each decision gives the reason and what it costs. "Brief" means the assessment brief, and "wireframe" means the screens drawn in it.

## Why this approach

Students open a notice board for a few seconds to see what is new. So the design answers one question first, "what haven't I read?", and keeps everything else quiet.

- **One screen, no navigation.** Notices are a few lines long. Opening them in place is quicker than going to a page and back, and the student keeps their place in the list.
- **Unread is the loudest thing on the screen.** Bold text, a "New" label and full opacity draw the eye, and still work without seeing colour.
- **Changes show at once, and failures are gentle.** The student never waits for a save, and a failed one says what happened and offers Retry.
- **Little motion and one accent colour.** The brief asks for "calm, clear and scannable". Movement is kept for things the student did.

**What it costs:** a long notice pushes the list down, and a student with a bad connection sees a change first and its rollback later.

## 1. The mood and the one screen

- **One screen, no navigation.** A notice opens **in place** (brief: "expands in place", no detail screen). `go_router` has a single route `/`.
- **Calm, clear, scannable** (brief). In practice:
  - static skeleton, no shimmer;
  - flat cards with an outline (elevation 0);
  - one accent colour (teal);
  - short animations (200 ms).

## 2. Screen anatomy

```
┌──────────────────────────────────────────┐
│ Notices                   বাং  Mark all read │  ← AppBar: title, language button, text button
├──────────────────────────────────────────┤
│ (All) (Unread 3) (Exams) (Classes) (General) │  ← chips, wrap to a 2nd line if needed
│ ┌──────────────────────────────────────┐ │
│ │ [icon] Title in bold ...         New │ │  ← unread card
│ │        2 h ago · Exams               │ │
│ └──────────────────────────────────────┘ │
│ ┌──────────────────────────────────────┐ │
│ │ [icon] Title regular (faded 70%)     │ │  ← read card
│ │        Yesterday · Classes           │ │
│ └──────────────────────────────────────┘ │
└──────────────────────────────────────────┘
```

| Part | Code |
|---|---|
| Screen, app bar, state switch, snackbar | `lib/features/notices/presentation/widgets/notices_screen.dart` |
| Chips + list + empty/caught-up | `notices_list.dart`, `filter_chips_bar.dart` |
| Card | `notice_card.dart` |
| Badge | `unread_badge.dart` |
| Skeleton | `notices_skeleton.dart` |
| Empty / error / caught-up | `state_message.dart` (shared layout), `empty_view.dart`, `error_view.dart`, `caught_up_view.dart` |
| Debug switches | `debug_sheet.dart` |

## 3. States

The screen picks its body with one `switch` on the feed (`notices_screen.dart`). **The order of the cases is the behaviour:**

| # | Feed state | Shows | Chips / Mark all read / badge | Pull to refresh |
|---|---|---|---|---|
| 1 | error, not loading | **Error view** (even if an older list exists) | hidden | yes |
| 2 | has a value, no error | **List** (kept on screen while refreshing) | shown | yes |
| 3 | anything else (first load, Retry after error) | **Skeleton**, 5 rows | hidden | no |

Inside the list (`notices_list.dart`):
- **The feed has no notices** → the empty view alone, without chips. Chips would only filter nothing.
- **The filter matches nothing**:
  - under **Unread** → the caught-up view;
  - under any other filter → the empty view.

### Decisions

1. **A failed load always shows the error view, even over an older list**.
   - **Why:** "turn off the internet → error state, Retry works after reconnecting" (brief, testing notes). If an old list hid the error, going offline and pulling to refresh would look like nothing happened.
   - **Trade-off:** a student who loses connection mid-session loses sight of notices they had already loaded until Retry succeeds.
2. **Loading after an error shows the skeleton, not the old error.**
   - **Why:** tapping Retry should visibly do something.
   - **Trade-off:** none worth naming.
3. **A refresh over a loaded list keeps the list; no skeleton flash.**
   - **Why:** flashing five grey rows on every pull is jarring and loses the scroll position.
   - **Trade-off:** the only loading cue is the pull indicator.
4. **The skeleton is static, with 5 rows shaped like a collapsed card** (square + long bar + 45 % bar).
   - **Why:** the brief's skeleton description, and the calm mood. A 5 s shimmer is a lot of movement.
   - **Trade-off:** it looks less "alive" than a shimmer.
5. **During loading and errors, only the title and the language button show.**
   - **Why:** the brief's loading description ("Header 'Notices' only"). A badge or Mark all read would refer to notices the student can't see.
   - **Trade-off:** the app bar changes shape when the list arrives.
6. **Every message view can be pulled to refresh** (`FullHeightScrollView`, `AlwaysScrollableScrollPhysics`).
   - **Why:** the student's instinct on an empty or broken screen is to pull.
   - **Trade-off:** none.

### Message views (shared `StateMessage` layout: 72 dp circle, 32 dp icon, bold title, grey message, optional action)

| View | Circle | Icon | Title (en) | Message (en) | Action |
|---|---|---|---|---|---|
| Empty | `primaryContainer` (pale teal) | `campaign_outlined` (megaphone), primary | No notices yet | New notices from your school show up here | none |
| Error | `dangerContainer` (danger red at 12 % light / 20 % dark) | `warning_amber_rounded`, `onSurfaceVariant` | Couldn't load notices | Check your connection and try again. | teal **Retry** pill (`FilledButton`, stadium shape) |
| Caught up | `primaryContainer` | `done_all`, primary | You're all caught up | No unread notices right now. | none |

The empty and error texts come from the brief. The caught-up message is ours; the brief only asks for a friendly "all caught up".

## 4. The notice card

1. **Unread is shown three ways, never by colour alone:**
   - bold title (w700 vs w400);
   - a **"New"** text label;
   - full opacity (read cards fade to 70 %).

   Screen readers hear **"Unread"** ("অপঠিত"), and "New" is excluded so it isn't read twice.
   - **Why:** brief ("unread stand out, read fade back") plus WCAG 1.4.1 (use of colour).
   - **Trade-off:** the 70 % fade lowers the meta line's contrast a little. 0.7 was chosen so the small grey meta text stays readable.
2. **An open card is always at full opacity, even when read.**
   - **Why:** the student is reading it right now.
   - **Trade-off:** none.
3. **The card expands in place with `AnimatedSize` (200 ms, top-aligned) and pushes the cards below down.** A collapsed title is capped at 2 lines with an ellipsis; an open card shows the full title and body.
   - **Why:** brief "expands in place".
   - **Trade-off:** a long body pushes the rest of the list off screen.
4. **Several cards can be open at once.**
   - **Why:** the brief is silent. Closing one card when another opens would move content under the student's finger.
   - **Trade-off:** the list can get long.
5. **Meta line: `<relative time> · <category>`.** Time is measured against the feed's `server_time`, not the phone clock.
   - Time formats: just now / N min ago / N h ago / Yesterday / weekday / short date.
   - In Bangla, digits are Bangla (`relative_time_text.dart`, `core/l10n/localized_number.dart`).
   - **Why:** the brief's API returns `server_time`, and phone clocks can be wrong.
   - **Trade-off:** the times describe the server's "now", which is frozen in the demo data.
6. **Category tile: a 40 dp rounded square** in `primaryContainer`, with icons:
   - exams → megaphone (`campaign_outlined`);
   - classes → `videocam_outlined`;
   - general → `description_outlined`.
   - **Why:** the wireframe icons; General isn't drawn, so the closest calm icon was used.
7. **Semantics:**
   - The card is one merged button with `expanded` state.
   - Its tap hint is "Show full notice" / "Hide full notice".

## 5. Marking read (optimistic)

1. **Opening an unread card marks it read at once.** "New" goes, the title un-bolds, and the badge counts down before the server answers (5 s mock delay). Closing a card never sends a request.
2. **If the save fails, the notice goes back to unread, its card closes**, and a dark snackbar says:
   - "Couldn't mark as read", or
   - "Couldn't mark all as read", with an amber **RETRY**.
3. **RETRY runs the same save again.**
4. A double tap sends one request: the notice is already read, or the save is pending.
5. **The snackbar (`notices_screen.dart`):**
   - It is floating, in the ink colour, with a 12 dp radius.
   - It closes after **6 s**. It stays open while a screen reader is on (`persist: MediaQuery.accessibleNavigationOf`).
   - A new failure replaces the old snackbar instead of queueing behind it.
   - **Why 6 s:** Material keeps a snackbar with an action open forever, and it goes stale once the notice is read some other way. 4 s (the default) is short to reach RETRY.
   - **Why persist:** a screen-reader user needs time to reach the action.
   - **Trade-off:** two failures close together show only the latest snackbar. The other notice is back to unread and can simply be reopened.
6. **Why the card closes on rollback:** an open card at full opacity would look "read" even though it isn't.
7. **Mark all read** is a text button in the app bar.
   - It is off when nothing is unread, and while any save is in flight.
   - Its text scale is capped at 1.34, the same cap the app bar puts on its title.
   - **Why:** brief Must have; the cap keeps it beside the title on a 360 dp phone at 2× text.
   - **Trade-off:** at very large text sizes the button text stops growing.
8. **Under the Unread filter, a card opened there stays listed until it is closed.**
   - **Why:** otherwise it would vanish under the finger the moment it becomes read.
   - **Opening Unread closes cards opened under other filters**, so read notices never appear there.

Full design: [optimistic read plan](plans/2026-12-10-optimistic-read.md).

## 6. Swipe and attachments

1. **Swiping a card either way flips it between read and unread.** The background behind the card says which way it will go, and the card springs back.
   - **Why:** one gesture to learn, and the notice clearly isn't deleted.
   - **Trade-off:** left and right can't do different things.
2. **UNDO appears after the save succeeds**, for 6 s. A failed swipe rolls back and offers RETRY.
   - **Why:** an Undo offered at once would race the save it is undoing.
   - **Trade-off:** it shows about 5 s after the swipe.
3. **Swiping an open notice to unread closes it**, because an unread notice reads as closed.
4. **Screen readers get the swipe as an action on the card**: "Mark as read" or "Mark as unread".
5. **An attachment chip shows the file name, even on a closed card.** Tapping it opens the link in a browser panel over the app, and closing the panel leads back to the notices. The notice is marked read, but its card stays closed.
   - **Why:** the student can see which notices have a file without opening them.
   - **Why it marks the notice read:** a student who has opened the exam routine has seen the notice, so "New" would be wrong.
   - **Trade-off:** those cards are taller. A student can also open the file without reading the notice's text; swiping makes it unread again.
   - Under Unread, the notice leaves the list, as it does after a swipe.
   - If nothing can open the link, a snackbar says "Couldn't open the attachment" and the notice stays unread.
   - If the save fails while the file is open, the notice goes back to unread, but the Retry snackbar may close before the student returns.

Full design: [bonus plan](plans/2026-12-10-feature-bonus.md).

## 7. Filters and badge

- **Chip order:** All, Unread (with count), Exams, Classes, General.
  - The wireframe draws All / Unread / Exams / Classes. General exists in the data, so it is added.
  - The category chips are a brief Bonus item, built because the wireframe draws them.
- **Chips wrap onto a second line** instead of scrolling sideways.
  - **Why:** every option stays visible, even at 2× text or in Bangla.
  - **Trade-off:** the list starts lower on small phones.
- **Selected chip:** teal fill, no checkmark (`chipTheme`).
- **The Unread chip's badge inverts colours when the chip is selected** (`onPrimary`), so it doesn't disappear into the teal.
- **Filtering is client-side**, so switching is instant (no 5 s wait).
- **Unread count badge** is shown once, on the Unread chip.
  - It is hidden at 0, and screen readers hear "Unread, N unread" on the chip.
  - **Why:** the brief asks for *an* unread count badge, the wireframe draws none beside the title, and the chip badge sits next to the filter it counts.
  - **Trade-off:** the count scrolls away with the chips.
- **The count ignores the filter**, so it always means "unread in total".

## 8. App bar

1. **The title "Notices" sits in a `FittedBox(scaleDown)`.** The title shrinks rather than being cut off.
   - **Why:** a 360 dp phone at 2× text in Bangla didn't fit (found in testing).
   - **Trade-off:** at the extreme the title gets smaller than other text.
2. **The language button shows the language it switches to, in that language: `বাং` in English, `EN` in Bangla**, with a tooltip ("Switch to Bangla" / "ইংরেজিতে দেখুন") that screen readers read instead of the short label.
   - **Why:** the user sees what a tap does without long-pressing for the tooltip; both labels are about an icon's width, so Mark all read still fits on 360 dp (proven by the 2× text tests in both languages).
   - **Trade-off:** the button's width differs slightly by language.
   - **Switching fades the screen in** (200 ms, opacity only, from the page colour; open cards, scroll and filter stay) and the label cross-fades. Skipped when "Remove animations" is on.
3. **The debug switches open by long-pressing the title, in debug builds** (`kDebugMenuEnabled`).
   - A release build has them only when made with `--dart-define=DEBUG_MENU=true`, as the downloadable APK is.
   - The switches are "Fail next load" and "Fail next save".
   - **Why:** nothing debug-only shows on screen or in screenshots.
   - **Trade-off:** reviewers need the README to find them.
4. **The DEBUG banner is hidden** (`debugShowCheckedModeBanner: false`).
   - **Why:** clean screenshots.

## 9. Theme

Brief palette, in `lib/core/theme/app_colors.dart` and `app_theme.dart`:

| Token | Light | Dark | Used for |
|---|---|---|---|
| primary | `#0891B2` | seed tone | selected chip, badge, Retry pill, empty/caught-up icon |
| primaryContainer | `#E6F6FA` | seed tone | icon tiles, empty/caught-up circle |
| ink (`onSurface`) | `#0F2530` | seed tone | text; light snackbar background |
| danger | `#E5484D` | `#FF6B6F` | error circle (low opacity) |
| `newLabel` | primary | `#5CC8E2` | "New" label (brand teal is too dark on dark surfaces) |
| `snackbarAction` | amber `#F5A524` | `#8F5500` | RETRY. Amber is drawn in the wireframe but is not in the palette, so it gets its own token. The dark value keeps 5.1:1 on the light snackbar (WCAG AA 4.5:1). |
| `skeleton` | `#DDE3EA` | `#2A3A44` | skeleton bars |

Rules:
- No colour or spacing literals in widgets.
- Spacing comes from `AppSpacing`: 4 / 8 / 12 / 16 / 24 / 32, radius 12, tile 40, illustration 72.
- Dark mode uses `ColorScheme.fromSeed(... dark)`, so contrast comes from Material's tonal palette. Only the error colour is pinned.

## 10. Language

- **English and Bangla:** every user-facing string is in `assets/translations/{en,bn}.json`, and both files have the same keys.
- **Notice title and body** are picked by locale (`Notice.title(languageCode)`), in the domain.
- **Bangla digits** are used in counts, badges and times.
- **An open card stays open when the language switches.**

| Key | English | Bangla |
|---|---|---|
| notices.title | Notices | বিজ্ঞপ্তি |
| notices.markAllRead | Mark all read | সব পঠিত করুন |
| language.tooltip | Switch to Bangla | ইংরেজিতে দেখুন |
| filters.all / unread | All / Unread | সব / অপঠিত |
| categories.* | Exams / Classes / General | পরীক্ষা / ক্লাস / সাধারণ |
| notice.new / unread | New / Unread | নতুন / অপঠিত |
| badge.unread | {count} unread | {count}টি অপঠিত |
| time.* | Just now / {n} min ago / {n} h ago / Yesterday | এইমাত্র / {n} মিনিট আগে / {n} ঘণ্টা আগে / গতকাল |
| empty.* | No notices yet / New notices from your school show up here | এখনো কোনো বিজ্ঞপ্তি নেই / স্কুলের নতুন বিজ্ঞপ্তি এখানে দেখা যাবে |
| error.* | Couldn't load notices / Check your connection and try again. / Retry | বিজ্ঞপ্তি লোড করা যায়নি / সংযোগ দেখে আবার চেষ্টা করুন। / আবার চেষ্টা |
| caughtUp.* | You're all caught up / No unread notices right now. | সব পড়া হয়ে গেছে / এখন কোনো অপঠিত বিজ্ঞপ্তি নেই। |
| saveFailed.* | Couldn't mark as read / Couldn't mark all as read / RETRY | পঠিত হিসেবে চিহ্নিত করা যায়নি / সব পঠিত করা যায়নি / আবার চেষ্টা |

The full list, including the loading label, the hints and the debug strings, is in the JSON files.

## 11. Accessibility summary

| Need | How | Test |
|---|---|---|
| Unread not by colour only | bold + "New" + opacity | `notice_card_test`: unread / read cards |
| Screen reader says unread | `Semantics(label: Unread)` | "unread notices are announced as Unread" |
| Swipe without swiping | an action on the card | "screen readers get the swipe as an action on the notice" |
| Expand state announced | `Semantics(expanded:, onTapHint:)` | **no test**: code only, manual TalkBack check |
| Badge read as a phrase | "Unread, N unread" on the chip | "screen readers hear the unread count as a phrase" |
| Snackbar reachable | persists with a screen reader on | "with a screen reader on, the snackbar stays until used" |
| Large text | chips wrap; title scales down; long Bangla titles don't overflow | "chips wrap…", "the title is never cut off…", "a long Bangla title at double text size…" |
| Skeleton is one announcement | "Loading notices" label, children excluded | **no test**: code only, manual check |

## 12. What was checked by eye

On one emulator (Pixel 7, Android 16): the 5 s skeleton, every state in light mode, the list in dark mode, airplane mode with Retry, Bangla, and read state after a restart. The [screenshots](../README.md#screenshots) show them.

Not checked: TalkBack by ear, and a real 360 dp phone. Tests cover the labels and the layout at that size.
