# Plan: `feature/setup`, closing the gaps

A check of the branch before merging found six shortcuts. The table shows each one, its fix and the reason.

## 1. Implementation plan (all on `feature/setup`; the open PR updates automatically)

| # | Shortcut found | Fix |
|---|---|---|
| 1 | Android app name is `notice_101`, the template value | `android:label="Notice 101"`. iOS `CFBundleName` also becomes `Notice 101`. The display name was already right. |
| 2 | `README.md` is Flutter's template ("A new Flutter project.") | A short real README: what the app is, requirements (Flutter 3.50.2), and how to run and test it. The full README still comes on `docs/readme`. |
| 3 | CI has no `permissions:` block, so it runs with default write access | Add `permissions: contents: read` (least privilege). |
| 4 | CI runs pile up on quick repeated pushes | Add `concurrency` with `cancel-in-progress`, so only the newest run per branch continues. |
| 5 | CI actions are pinned by tag (`@v4`, `@v2`), which can be moved to different code | Pin to commit SHAs, with the tag as a comment. Add `.github/dependabot.yml` so GitHub opens update PRs for those pins. |
| 6 | `context.localizationDelegates.first` assumes easy_localization's list order. Nothing tests that Material localizations work in Bangla. | Add a widget test that `MaterialLocalizations` resolves in `bn`. If easy_localization ever changes that order, CI fails instead of the app. |

There's also one item to verify, not fix: dark-mode snackbar RETRY contrast (amber `#B86E00` on `#E3EEF2`). If the ratio is below the WCAG minimum of 4.5:1 for normal text, the colour changes.

The default Flutter app icon stays. A custom icon is design work outside the brief, so it goes in README → What I cut, stated openly.

## 2. Scenarios
- Install the app: the launcher shows **Notice 101**.
- Open the repo: the README explains the project and how to run it.
- Push twice quickly: the first CI run is cancelled and the second completes.
- Dependabot opens a PR when a pinned action has a new release.

## 3. Edge cases
- A wrong SHA would break CI. Each SHA is read from the action's real tag with `git ls-remote`, and CI has to pass.
- `cancel-in-progress` must only cancel runs on the same branch, not runs on `main`. The concurrency group is keyed per branch.
- Dependabot could open noisy PRs. Limit it to the GitHub Actions ecosystem, weekly.
- The app label in Bangla: "Notice 101" is a brand name, so it stays the same in both languages, as with most apps.

## 4. Audit
- **Brief:** nothing conflicts. This tightens "flutter analyze clean" and makes the README section real early.
- **Layer rules:** no code in `lib/` changes, apart from possibly the dark snackbar colour token.
- **Risk:** low. Every change is config, docs or tests, and all are checked by running CI.

## 5. Optimization
- `concurrency` saves CI minutes.
- The new test is one small widget test, adding milliseconds.
- No new packages.

**Commit:** branch `feature/setup`, message `chore: harden ci and replace template placeholders`. That brings `main` + `feature/setup` to 3 commits, which meets the brief's minimum.

---

## As built
Built as planned. `android:label="Notice 101"`, iOS `CFBundleName` "Notice 101", a real README, CI `permissions: contents: read`, `concurrency`, actions pinned by SHA and `dependabot.yml` are all present.

| Plan said | Code now | Why |
|---|---|---|
| Dependabot for GitHub Actions only | also a grouped weekly `pub` entry | added on chore/repo-config (PR #3) |
| Dark snackbar RETRY `#B86E00` | `#8F5500` (`lib/core/theme/app_colors.dart`) | contrast check: recomputed `#8F5500` on `#E3EEF2` = 5.13:1 (passes WCAG AA); the planned `#B86E00` was 3.37:1 (fails) |
| separate test that `MaterialLocalizations` resolves in bn | folded into the end of `test/app_smoke_test.dart` | same check, one fewer file |
| cancel duplicate runs on every branch | `cancel-in-progress` only for pull requests | pushes to main always finish |
