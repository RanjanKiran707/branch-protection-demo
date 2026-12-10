# Branch protection demo (Dart + GitHub Actions)

A tiny Dart package whose whole purpose is to prove that **`main` cannot be
merged into until CI passes**. Built to be poked at.

## What is enforced

A GitHub *ruleset* (`tool/main-protection.json`) on the default branch requires:

| Rule | Effect |
|---|---|
| Pull request before merging | No direct pushes to `main` |
| Required status checks: `analyze`, `test` | Both CI jobs must be green |
| Strict / up-to-date branch | Your PR must be rebased on latest `main` before merge |
| Block force pushes | No `git push --force` to `main` |
| Block deletions | `main` cannot be deleted |
| Empty `bypass_actors` | **Even the repo owner is blocked** — no "admin merge" |

Approvals are deliberately set to **0** so you can merge your own PRs while
testing. Add `"required_approving_review_count": 1` when you want review
sign-off too.

## Files

```
lib/branch_protection_demo.dart   # add / subtract / multiply / divide
test/…                            # unit tests → the "test" check
bin/…                             # tiny CLI → `dart run`
.github/workflows/ci.yml          # CI jobs: analyze + test
tool/main-protection.json         # the ruleset definition
tool/apply-protection.ps1         # applies the ruleset via gh api
```

## Reproduce from scratch

```powershell
# 1. Push the project and create the repo
git init -b main
git add .
git commit -m "Initial project with tests and CI"
gh repo create branch-protection-demo --public --source=. --push

# 2. Let CI run once on main (the check name must exist before it can be required)
gh run watch

# 3. Apply the branch ruleset
.\tool\apply-protection.ps1
```

## Prove it works

```powershell
# Break a test on a feature branch
git checkout -b feature/break-it
# ...edit lib/branch_protection_demo.dart so `multiply` returns a + b...
git commit -am "Break multiply"
git push -u origin feature/break-it
gh pr create --fill

# The "test" check fails and the PR is BLOCKED:
gh pr view --json mergeStateStatus,statusCheckRollup
gh pr merge --squash        # -> rejected

# Fix it, push, watch it go green, then merge:
git commit -am "Fix multiply"
git push
gh pr view --json mergeStateStatus   # -> CLEAN (mergeable)
gh pr merge --squash --delete-branch
```

## Things to try

- `git push origin main` from a local commit → **rejected** (no direct pushes).
- `git push --force origin main` → **rejected**.
- Open two PRs; merge one, then look at the other → it goes **BEHIND** and is
  blocked until you update the branch (strict up-to-date policy).
- Check *Settings → Rules → Rulesets* in the web UI to see it mirrored.

## Local checks (same as CI)

```powershell
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```
