# Session 32: Firebase for mobile: the platform and setup

**Goal:** Add Firebase to both apps, talk only to the local emulators in debug builds, and make it impossible for a debug build to reach production.

Slides: deck 32. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.

The starter has no Firebase at all: the hello screen keeps messages in memory, with TODOs where Firebase goes.

## Run it

```bash
# Terminal 1: the backend (see ../README.md for setup)
cd ../backend && npm run emulators
# Terminal 2: seed users and orders
cd ../backend && npm run seed

# Flutter
cd flutter/solution && flutter test && flutter run
# Android: open android/solution in Android Studio, run the debug build
cd android/solution && ./gradlew testDebugUnitTest
```

## Exercise (from the deck)

1. Start the backend: `npm run emulators` in `../backend`.
2. Add Firebase. Flutter: `firebase_core`, `cloud_firestore`, `Firebase.initializeApp`. Android: the Google Services plugin and the BoM.
3. Switch to the emulators in debug builds only, before any other Firebase call.
4. Write one `hello` document from the app and find it in the Emulator UI (localhost:4000).
5. Guard production: dev is the default, and there are no prod options until someone configures them on purpose.

**You're done when** your debug build talks only to the emulators, and you can show the document it wrote in the Emulator UI.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/firebase/options.dart` | `optionsFor(env)`: dev is a `demo-` project; prod throws until configured |
| flutter: `lib/firebase/emulators.dart` | One place that points every SDK at the emulators |
| flutter: `lib/main.dart` | `ENV` defaults to dev; emulators only in debug dev builds |
| android: `app/build.gradle.kts` | Google Services plugin, BoM, `USE_EMULATORS` per build type |
| android: `OrdersApp.kt` | `useEmulator` before any other call |
| android: `src/debug/res/xml/` | Cleartext only to 10.0.2.2/localhost, only in debug |

## Check yourself

- Why does `optionsFor('prod')` throw instead of returning something?
- What happens if you call `useEmulator` after the first Firestore read?
