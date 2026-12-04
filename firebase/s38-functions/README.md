# Session 38: Cloud Functions for Firebase

**Goal:** Move the decisions the app can't be trusted with onto the server, and make every function safe to run twice (the warm-up).

Slides: deck 38. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 37's solution.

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

Functions exercise:

```bash
cd backend/starter && npm ci && npm --prefix functions ci
npm run test:emulators   # cancel and trigger tests fail until you finish the TODOs
```

## Exercise (from the deck)

1. `cancelOrder`: auth, validation, and a transaction (`backend/starter/functions/src/orders/cancel.ts`).
2. Call it from Flutter or Kotlin, mapping error codes to results.
3. A status trigger that writes one event per change (`events.ts`).
4. An idempotent refund email: a key from the order, `create()` as a lock (`refund.ts`).
5. Prove it with the emulator tests, which call everything twice.

**You're done when** a shipped order shows “already shipped”, and doing anything twice gives one event and one email.

## What's in the solution

| File | What it shows |
|---|---|
| `backend/starter/` | The backend with `cancel`, `events` and `refund` as TODO stubs |
| `../backend/functions/src/orders/` | The finished functions |
| `../backend/tests/functions.test.ts` | Callable and trigger tests against the emulators |
| flutter: `lib/orders/orders_functions.dart` | Results, never `FirebaseFunctionsException` |
| android: `orders/OrdersFunctions.kt` | The same, with a fake-able `Invoke` |

## Check yourself

- Why is the refund key built from the order ID, not `event.id`?
- What would `retry: true` do to a function that isn't idempotent?
