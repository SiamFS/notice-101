# Plan: skip app checks for docs-only changes

**Status:** built 2026-12-12. The matching script was tested locally with 11 cases and a git failure. The skip itself can only be seen on GitHub, on the first docs-only pull request.

## Finding
`ci.yml` triggers on every pull request into `main` and every push to `main`, with no look at which files changed. PR #9 changes docs, images and `ci.yml`; no app code. Ruleset `protect-main` requires `check` and `android-build`.

## Decisions
| Decision | Why | Trade-off |
|---|---|---|
| Skip at job level, not with `paths-ignore` | A workflow skipped by path filters never reports its required checks, so the PR stays blocked. A skipped job reports "Success" (GitHub docs, control-jobs-with-conditions) | One short extra job per run |
| List what counts as docs; everything else runs CI | An unknown file type is then checked, not missed | New docs locations must be added |
| A few lines of `git diff`, no third-party action | Nothing new to trust or update | Small script to maintain |
| If detection fails, run everything | A skipped required job counts as passed, so failure must not skip | None |

## 1. Implementation
```yaml
  changes:
    runs-on: ubuntu-latest
    timeout-minutes: 5
    outputs:
      app: ${{ steps.diff.outputs.app }}
    steps:
      - uses: actions/checkout@<same pinned sha>
        with:
          fetch-depth: 2   # the merge commit and its first parent
          persist-credentials: false
      - id: diff
        run: |
          files=$(git diff --name-only HEAD^1 HEAD)
          if [ -n "$files" ] && ! grep -qvE '^(docs/|[^/]+\.md$|\.github/pull_request_template\.md$)' <<< "$files"; then
            echo "app=false" >> "$GITHUB_OUTPUT"
          else
            echo "app=true" >> "$GITHUB_OUTPUT"
          fi

  check:            # and android-build
    needs: changes
    if: ${{ !cancelled() && needs.changes.outputs.app != 'false' }}
```
README Testing and CI: one sentence saying docs-only changes skip the app checks.

## 2-3. Scenarios and edge cases
| Case | Expected |
|---|---|
| Docs-only PR | Both jobs skipped, PR can merge |
| Any Dart, asset, Android, iOS, pubspec or test change | Both run |
| Docs plus code | Both run |
| `ci.yml` changed (PR #9) | Both run: the workflow itself must be tested |
| Dependabot | Both run |
| Merge to main of a docs-only PR | Skipped; HEAD^1 is the previous main (merge commits only) |
| Detection job fails or diff is empty | Both run |
| New push to a PR | Older run cancelled, as now |

## 4. Audit
Brief is silent on CI; engineering support. Permissions stay `contents: read`. Job names unchanged, so the ruleset needs no edit.
Test: run the file-matching script locally against each case. Real skip can only be proven by the first docs-only PR after merge.

## 5. Optimization
Docs-only runs drop from about 3 minutes with two Flutter setups to one short checkout.
