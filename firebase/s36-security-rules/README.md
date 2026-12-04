# Session 36: Firestore Security Rules

**Goal:** Lock down the data: owners read their orders, staff read all; writes are validated field by field; every condition has a test that breaks it.

Slides: deck 36. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 35's solution.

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

Rules only:

```bash
cd backend/solution && npm ci && npm run test:emulators   # 26 passing
cd backend/starter && npm ci && npm run test:emulators    # 11 failing: your exercise
```

## Exercise (from the deck)

1. Start from `backend/starter/firestore.rules`: locked.
2. Open reads for owners and staff; fix any query the rules reject (rules aren't filters).
3. Validate creates: owner, known fields, status, sizes, currency, server time.
4. Restrict updates: owners edit the note; staff change the status.
5. Prove it: `npm ci && npm run test:emulators` in `backend/starter` until all 26 tests pass.

**You're done when** the rules tests pass, the app's list still works, and Bob can't read or change Alice's orders.

## What's in the solution

| File | What it shows |
|---|---|
| `backend/starter/` | Locked rules with TODOs; the same 26 tests (11 fail until you're done) |
| `backend/solution/` and `../backend/firestore.rules` | The finished rules |
| `../backend/tests/firestore.rules.test.ts` | Table-driven `assertFails`: one per condition |
| flutter: `lib/staff/staff_screen.dart` | Staff dashboard, gated by the `role` claim (rules check it too) |
| flutter/android: `firestore_errors` | `permission-denied` and friends, in plain English |

## Check yourself

- Why is listing all orders denied even when every order is yours?
- Which conditions in `validNewOrder` would a modified app try to break?
