# App Development Series — sample code

Companion code for the 30-session lecture series (decks in the parent folder).
Every session that has hands-on work has a folder here with:

- `starter/` — where the exercise begins
- `solution/` — one way to finish it
- `README.md` — what the code shows, how to run it, and a walkthrough of the key files

For the two app tracks, each session's **starter is the previous session's solution**, so
the same orders app grows from a static list (session 11) to an offline-first, background-synced
app (session 18), and again in Flutter (sessions 21–26).

## Index

| # | Session | Folder |
|---|---|---|
| 02 | Git the way teams use it | [foundations/s02-git-conflict](foundations/s02-git-conflict) |
| 03 | Clean code and SOLID | [foundations/s03-signup-refactor](foundations/s03-signup-refactor) |
| 05 | Dependency injection from first principles | [foundations/s05-manual-di](foundations/s05-manual-di) |
| 07 | Async programming demystified | [foundations/s07-async-bugs](foundations/s07-async-bugs) |
| 08 | Testing strategy | [foundations/s08-testing](foundations/s08-testing) |
| 10 | Anatomy of an Android app | [android/s10-process-death](android/s10-process-death) |
| 11 | Jetpack Compose fundamentals | [android/s11-compose](android/s11-compose) |
| 12 | State in Compose | [android/s12-state](android/s12-state) |
| 13 | Navigation in Compose | [android/s13-navigation](android/s13-navigation) |
| 14 | Coroutines and Flow in depth | [android/s14-flow-search](android/s14-flow-search) |
| 15 | Networking with Retrofit and serialization | [android/s15-networking](android/s15-networking) |
| 16 | Local data and offline-first | [android/s16-offline](android/s16-offline) |
| 17 | Dependency injection with Hilt | [android/s17-hilt](android/s17-hilt) |
| 18 | Background work and notifications | [android/s18-background-sync](android/s18-background-sync) |
| 19 | Dart for experienced developers | [flutter/s19-dart-basics](flutter/s19-dart-basics) |
| 20 | How Flutter renders | [flutter/s20-render-jank](flutter/s20-render-jank) |
| 21 | Layouts and responsive UI | [flutter/s21-adaptive](flutter/s21-adaptive) |
| 22 | State management compared | [flutter/s22-state-mgmt](flutter/s22-state-mgmt) |
| 23 | Navigation with go_router | [flutter/s23-go-router](flutter/s23-go-router) |
| 24 | Networking and JSON in Flutter | [flutter/s24-dio-json](flutter/s24-dio-json) |
| 25 | Local storage in Flutter | [flutter/s25-offline](flutter/s25-offline) |
| 26 | Platform channels and native interop | [flutter/s26-platform-channels](flutter/s26-platform-channels) |
| 27 | Performance and profiling | [shipping/s27-janky-list](shipping/s27-janky-list) |
| 28 | Mobile app security | [shipping/s28-vulnerable-apk](shipping/s28-vulnerable-apk) |
| 29 | CI/CD for mobile | [shipping/s29-ci](shipping/s29-ci) |
| 30 | Publishing and life after launch | [shipping/s30-release-plan](shipping/s30-release-plan) |

## Requirements

- **Android projects:** Android Studio (recent stable), JDK 17+, Android SDK 36.
  Open a `solution/` or `starter/` folder directly in Android Studio.
- **Flutter projects:** Flutter 3.44 (CI pins 3.44.0; newer versions may need `freezed`/`bloc_test` upgrades). Run `flutter pub get`, then
  `dart run build_runner build` where the README says so.
- **Mock server (sessions 15+ and 24+):** Node.js 18+. See [mock-server](mock-server).

## Shared pieces

- `android/gradle/libs.versions.toml` — one version catalog used by every Android project.
- `mock-server/` — a tiny orders API with deliberately awkward data (unknown statuses,
  missing fields, a 409 on cancel) so the warm-up bugs from sessions 15 and 24 can be reproduced.
- `tools/make-starters.ps1` — regenerates each session's `starter/` from the previous solution.
- `tools/test-android.ps1`, `tools/test-flutter.ps1` — build and test every solution locally.
- `.github/workflows/` — this repo's CI, which builds and tests every project on each pull request
  (see [shipping/s29-ci](shipping/s29-ci) for single-app workflows to copy).

A few sessions use different folder names: `s27` has `android/starter` and `android/solution`
(the Flutter half is `flutter/s20-render-jank`), and `s28` has `vulnerable/` and `fixed/`.

## Using this in class

Each deck's exercise slide names the folder to open. Students start from `starter/`;
`solution/` is there to compare against afterwards, not to copy from first.
