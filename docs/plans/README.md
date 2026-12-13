# Implementation plans

The plans behind each branch, written with AI and approved before coding. They are lightly edited for reading. Most end with "As built", which lists where the code ended up different.

| Plan | Covers | Pull request |
|---|---|---|
| [Project setup](2026-12-09-setup.md) | Theme, languages, CI | [#1](https://github.com/SiamFS/notice-101/pull/1) |
| [Setup hardening](2026-12-10-setup-hardening.md) | App name, CI safety, contrast | [#1](https://github.com/SiamFS/notice-101/pull/1) |
| [Data layer](2026-12-10-data-layer.md) | Mock API, models, repository, saved read state | [#4](https://github.com/SiamFS/notice-101/pull/4) |
| [Notices screen](2026-12-10-notices-ui.md) | List, filter chips, loading, empty and error views | [#5](https://github.com/SiamFS/notice-101/pull/5) |
| [Optimistic read](2026-12-10-optimistic-read.md) | Mark as read, rollback, Retry, double taps. Rewritten after the build | [#6](https://github.com/SiamFS/notice-101/pull/6) |
| [Bonus](2026-12-10-feature-bonus.md) | Swipe with Undo, attachment chip | [#7](https://github.com/SiamFS/notice-101/pull/7) |
| [App bar](2026-12-11-fix-app-bar-header.md) | Unread count, language button, language fade | [#8](https://github.com/SiamFS/notice-101/pull/8) |
| [CI for docs-only changes](2026-12-12-ci-docs-only.md) | Skipping app checks when only docs change | [#10](https://github.com/SiamFS/notice-101/pull/10) |
| [APK and setup guide](2026-12-13-apk-and-setup-guide.md) | Small downloadable APKs, first-time setup steps | [#11](https://github.com/SiamFS/notice-101/pull/11) |
| [App icon and one APK](2026-12-13-app-icon-and-single-apk.md) | Launcher icon, one APK for phones and emulators | [#12](https://github.com/SiamFS/notice-101/pull/12) |
| [Sample attachments](2026-12-13-sample-attachments.md) | Real PDFs behind the attachment chips | [#14](https://github.com/SiamFS/notice-101/pull/14) and a follow-up |

These are working notes, so some details are older than the code:

- For the app as it is now, see the [architecture guide](../ARCHITECTURE.md) and [UX design](../UX_DESIGN.md).
- "Not checked on a device" was true on that day. Airplane mode, restart, dark mode and the integration tests were checked later on an emulator.
- Paths starting with `.docs/` are package docs kept on my computer.
