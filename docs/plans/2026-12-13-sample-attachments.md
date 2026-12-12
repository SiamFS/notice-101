# Plan: sample PDFs for the attachment chips

**Status:** approved and built (2026-12-13). Checked again on a phone or emulator after the merge, when the links go live.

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
