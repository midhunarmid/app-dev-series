# Firebase module: sessions 32–43

The orders app gets a real backend: sign-in, Firestore, Storage, Cloud Functions, push,
Crashlytics, Remote Config, App Check and an AI assistant. Every session has the same
app twice, in **Flutter** (`flutter/`) and **Android/Kotlin** (`android/`), each with a
`starter/` and a `solution/`. Each starter is the previous session's solution.

Everything runs against the **Firebase Emulator Suite** with a `demo-orders` project:
no Firebase account, no billing, nothing leaves your laptop.

| # | Session | Folder | The app gains |
|---|---|---|---|
| 32 | Firebase for mobile: setup | [s32-setup](s32-setup) | Firebase, environments, emulators |
| 33 | Authentication | [s33-auth](s33-auth) | Guests, email and Google sign-in, linking, a login guard |
| 34 | Firestore: data modeling | [s34-firestore-model](s34-firestore-model) | Typed orders, tolerant converters |
| 35 | Firestore in the app | [s35-firestore-app](s35-firestore-app) | Live lists, filters, cursors, offline state, a transaction |
| 36 | Security Rules | [s36-security-rules](s36-security-rules) | Rules with tests; a staff dashboard |
| 37 | Cloud Storage | [s37-storage](s37-storage) | Order photos: shrink, upload, link, display |
| 38 | Cloud Functions | [s38-functions](s38-functions) | Server-side cancel and checkout, idempotent triggers |
| 39 | Push with FCM | [s39-fcm](s39-fcm) | “Your order has shipped”, in every app state |
| 40 | Crashlytics and Performance | [s40-crashlytics-perf](s40-crashlytics-perf) | Error reporting, safeCall, custom traces |
| 41 | Analytics and Remote Config | [s41-analytics-config](s41-analytics-config) | An event catalogue, typed flags, a real kill switch |
| 42 | App Check | [s42-app-check](s42-app-check) | Debug vs Play Integrity providers, enforced calls |
| 43 | Firebase AI Logic | [s43-ai-logic](s43-ai-logic) | A grounded, checked order assistant |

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
