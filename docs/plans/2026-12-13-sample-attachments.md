# Plan: sample PDFs for the attachment chips

**Status:** approved and built (2026-12-13). The way the PDFs open changed after pull request #14, and so did what a tap does to the notice; see the last two sections.

## Problem
Three notices have an attachment. Their links pointed to `example.com`, so tapping a chip opened that site's example page, which looked like a mistake.

## Decisions

| Decision | Reason | Trade-off |
|---|---|---|
| Three sample PDFs that match their notices | A tap opens what the notice promises | Not asked for by the brief: "Show an attachment chip when a notice has a link" |
| Stored in `assets/mock/attachments/`, next to `notices.json` | The mock data stays together | Not bundled in the app: Flutter only includes files directly inside a listed folder |
| Opened from GitHub's file page | It shows the PDF on the page. The raw link gave a blank page in Chrome on Android | Needs a connection, and the links break if the repository moves |
| README downloads use `releases/latest` | The links keep working between a merge and the next release | They always give the newest APK |

## Scenarios

| Scenario | Expected |
|---|---|
| Tap a chip | The browser shows the PDF; the notice doesn't open and isn't marked read |
| Bangla | The same PDF, which has the Bangla title under the English one |
| Offline | The browser shows its own offline page |
| A link is added without its file | A test fails |

## Audit
- All data is fictional: roll numbers instead of names, and a footer on every page says so.
- No app code changes. The chip still shows the last part of the link as the file name.

## Changed after pull request #14: open the PDF over the app

Opening GitHub's file page worked, but the student saw a GitHub page with the PDF inside it, in a separate app.

| Decision | Reason | Trade-off |
|---|---|---|
| Open links in the browser's panel (`LaunchMode.inAppBrowserView`) | Only the PDF shows, and closing it leads back to the notices. No new package | Needs a connection. An old browser may download the PDF instead |
| Serve the PDFs with GitHub Pages | It sends them as `application/pdf`, so the browser can show them. GitHub's raw link doesn't | Pages has to stay on |
| No PDF viewer inside the app | The brief asks for a single screen. A viewer adds a package, a screen and its own loading and error states | No offline PDFs |

If a phone has no browser at all, the plugin falls back to a basic web view, which can't show a PDF.

## Changed after pull request #14: opening the PDF marks the notice read

The notice stayed "New" after its PDF was opened, which looked like a mistake. This replaces decision D6 of the [bonus plan](2026-12-10-feature-bonus.md).

| Decision | Reason | Trade-off |
|---|---|---|
| Opening the attachment marks the notice read | The student has seen what the notice is about. The brief doesn't cover this case | They may not have read the notice's text. A swipe makes it unread again |
| The card stays closed | They tapped the file, not the notice | None |
| Mark it read only after the link opens | If nothing opened, they haven't seen anything | None |
| Use the existing `markRead` | Rollback, Retry and the double-tap guard already work | If the save fails while the PDF is open, the Retry snackbar may close before they return |

| Scenario | Test |
|---|---|
| Marked read at once, count drops, card stays closed | `notices_screen_test`, `opening an attachment` |
| The link can't open: snackbar, still unread | Same group |
| The save fails: rollback, then Retry | Same group |
| The card leaves the list before the link opens | Same group |
| Under Unread, the notice leaves the list | Same group |
| Already read: no request | `notice_card_test`, `attachment chip` |
