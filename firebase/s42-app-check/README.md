# Session 42: App Check and production hardening

**Goal:** Only the genuine app gets in: debug providers in debug builds only, Play Integrity and App Attest in release, and enforced, single-use tokens for checkout.

Slides: deck 42. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 41's solution.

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

1. Add App Check: the debug provider in debug, Play Integrity in release.
2. Register your debug token and watch requests show as verified (needs a dev project).
3. Protect `placeOrder` with `enforceAppCheck` and limited-use tokens.
4. A list limit on products, with a rules test (`../backend`).
5. Fill in the production checklist from the deck for the orders app.

**You're done when** your debug build's requests are verified, `placeOrder` rejects calls without a token, and the checklist is filled in.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/firebase/app_check.dart` | Providers chosen per build; a test that release never uses debug |
| android: `src/debug/.../AppCheckSetup.kt` | Debug provider, from a `debugImplementation` dependency |
| android: `src/release/.../AppCheckSetup.kt` | Play Integrity |
| backend: `functions/src/orders/place.ts` | `enforceAppCheck` and `consumeAppCheckToken` outside the emulator |
| backend: `firestore.rules` → products | `allow list: if request.query.limit <= 50` |

## Check yourself

- Why can't the debug provider end up in a release APK here?
- Which App Check metric would have flagged the warm-up?
