# Firebase module: sessions 32–43

The orders app gets a real backend: sign-in, Firestore, Storage, Cloud Functions, push,
Crashlytics, Remote Config, App Check and an AI assistant. Every session has the same
app twice, in **Flutter** (`flutter/`) and **Android/Kotlin** (`android/`), each with a
`starter/` and a `solution/`. Each starter is the previous session's solution.

Everything runs against the **Firebase Emulator Suite** with a `demo-orders` project:
no Firebase account, no billing, nothing leaves your laptop.

| # | Session | Folder | The app gains | Slide code |
|---|---|---|---|---|
| 32 | Firebase for mobile: setup | [s32-setup](s32-setup) | Firebase, environments, emulators | [gist](https://gist.github.com/midhunarmid/6c737d98911e85712580f5efb79f3a01) |
| 33 | Authentication | [s33-auth](s33-auth) | Guests, email and Google sign-in, linking, a login guard | [gist](https://gist.github.com/midhunarmid/e8ff42aa6bae2cc4a01866811c8f5d7e) |
| 34 | Firestore: data modeling | [s34-firestore-model](s34-firestore-model) | Typed orders, tolerant converters | [gist](https://gist.github.com/midhunarmid/3171e79e2dc758f1571149148cf0e2c4) |
| 35 | Firestore in the app | [s35-firestore-app](s35-firestore-app) | Live lists, filters, cursors, offline state, a transaction | [gist](https://gist.github.com/midhunarmid/c10d50ba90a163bfae03793109c66e8a) |
| 36 | Security Rules | [s36-security-rules](s36-security-rules) | Rules with tests; a staff dashboard | [gist](https://gist.github.com/midhunarmid/dc41682dc9f6e27a9cae55a46fe49122) |
| 37 | Cloud Storage | [s37-storage](s37-storage) | Order photos: shrink, upload, link, display | [gist](https://gist.github.com/midhunarmid/1847bbf018d37d53106e75f910673cef) |
| 38 | Cloud Functions | [s38-functions](s38-functions) | Server-side cancel and checkout, idempotent triggers | [gist](https://gist.github.com/midhunarmid/8b93f838260743cd4ee0a6842e51a523) |
| 39 | Push with FCM | [s39-fcm](s39-fcm) | “Your order has shipped”, in every app state | [gist](https://gist.github.com/midhunarmid/dd17ef508ad463e1592ed3d855f42ae9) |
| 40 | Crashlytics and Performance | [s40-crashlytics-perf](s40-crashlytics-perf) | Error reporting, safeCall, custom traces | [gist](https://gist.github.com/midhunarmid/6b3d85f7f499fca10fb953c3ef769e25) |
| 41 | Analytics and Remote Config | [s41-analytics-config](s41-analytics-config) | An event catalogue, typed flags, a real kill switch | [gist](https://gist.github.com/midhunarmid/9705928f17b8cc5ee7b792a45d6f7ce7) |
| 42 | App Check | [s42-app-check](s42-app-check) | Debug vs Play Integrity providers, enforced calls | [gist](https://gist.github.com/midhunarmid/c5d315603217b2f45fbff7df6dabdd9e) |
| 43 | Firebase AI Logic | [s43-ai-logic](s43-ai-logic) | A grounded, checked order assistant | [gist](https://gist.github.com/midhunarmid/62adda92ea62805ecf72f33fcb07d1ad) |

## The backend: [backend/](backend)

One backend serves every session: rules, indexes, storage rules, Cloud Functions, a seed
script and tests that run against the emulators.

```bash
cd firebase/backend
npm ci && npm --prefix functions ci
npm run emulators        # terminal 1: all emulators + the Emulator UI on :4000
npm run seed             # terminal 2: 3 users (password123), 6 products, 25 orders
npm run test:emulators   # rules, storage rules and functions tests (39 tests)
```

You need Node 22 and Java 21 (Android Studio's bundled JDK works:
`JAVA_HOME=<Android Studio>/jbr`), plus the Firebase CLI (`npm i -g firebase-tools`).

Seeded users: `alice@example.com`, `bob@example.com` and `sam@example.com` (staff), all with
the password `password123`.

## Running the apps

- **Flutter:** `cd <session>/flutter/solution && flutter run`. Debug builds use the
  emulators automatically (10.0.2.2 on the Android emulator).
- **Android:** open `<session>/android/solution` in Android Studio and run the debug build.
- **A real phone over USB:** `adb reverse tcp:8080 tcp:8080` (and 9099, 9199, 5001).

Sessions 39–43 use services the emulators don't cover (FCM, Crashlytics, Remote Config,
App Check, AI Logic). Their logic is unit-tested with fakes; to see them for real, connect a
dev project of your own with `flutterfire configure` or your own `google-services.json`.

## Tests

```powershell
.\tools\test-firebase.ps1            # every solution: Flutter, Android and the backend
.\tools\test-firebase.ps1 -Starter   # starters compile and their tests pass
```
