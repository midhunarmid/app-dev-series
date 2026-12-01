# Session 29 — CI/CD: build a PR pipeline

Two kinds of workflow live in this repo:

| Where | What it's for |
|---|---|
| `workflows/` (this folder) | **Copy these** into your own single-app repo. They match the deck's slides. |
| `/.github/workflows/` (repo root) | This repo's own CI: builds and tests every project in the series. |

## Exercise (from the deck)

Use the GitHub repository you brought (or a fork of this one).

1. **Add a workflow.** Copy `workflows/android-pr.yml` or `workflows/flutter-pr.yml` to
   `.github/workflows/` in your repo, commit and push a branch.
2. **Make it fast.** Check the run's log: is Gradle or pub cached on the second run? Push again
   to the same PR while it runs: does `cancel-in-progress` stop the old run?
3. **Upload an artifact.** Download the debug APK from the run's summary page and install it.
4. **Break it on purpose.** Open a PR with a failing test, then one with badly formatted code.
   Both should turn the check red.
5. **Stretch: flavors.** Add `dev` and `prod` product flavors with different `BASE_URL`s
   (see `shipping/s28-vulnerable-apk/fixed/app/build.gradle.kts` for `buildConfigField`).

**You're done when** opening a PR runs lint, tests and a build, and a broken test turns it red.

## A sample PR workflow

```text
git switch -c feature/order-notes
# … change code, add a test …
git push -u origin feature/order-notes
# open the PR → the "Android PR" check runs
# red? read the log, fix, push again (the old run is cancelled)
# green + one review → squash and merge
```

Then protect `main`: Settings → Branches → require the check to pass before merging.

## How this repo's CI works

- `android.yml`: a matrix of every Android project; `testDebugUnitTest assembleDebug` on each.
- `flutter.yml`: analyze and test each solution; starters are only analyzed (some fail on purpose).
- `foundations.yml`: Kotlin solutions' tests, starters compile, and a smoke test of the mock server.
- `paths:` filters mean a change to `flutter/` doesn't rebuild Android.

## Check yourself

- Why does the repo CI build *starters* at all?
- Which step would you move to a nightly job if PR checks took 20 minutes?