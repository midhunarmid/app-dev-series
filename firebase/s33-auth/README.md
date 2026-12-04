# Session 33: Firebase Authentication

**Goal:** Everyone shops as a guest first. Signing in links the real account to the guest, so nothing is lost (the warm-up), and the account screen is guarded.

Slides: deck 33. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 32's solution.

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

1. Sign in anonymously on first launch.
2. Add email and Google sign-in, using the Auth emulator's fake Google accounts.
3. Link instead of replacing; when the account already exists, carry the guest's cart across.
4. Guard the account screen: to login, then back where they were going.
5. Delete my account, with re-authentication when Firebase asks for it.

**You're done when** a guest's cart is still there after signing in with Google, and the account screen can't be reached while signed out.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/auth/auth_repository.dart` | Guests, sign-in, `upgrade()` and `AccountUpgrade` (the warm-up fix) |
| flutter: `lib/router.dart` | go_router guard driven by `authStateChanges()` |
| flutter: `lib/auth/google_sign_in.dart` | google_sign_in 7: ID token in, Firebase credential out |
| android: `auth/AccountUpgrade.kt` | The same upgrade logic, testable with fakes |
| android: `auth/AuthRepository.kt` | Auth state as a `StateFlow` via `callbackFlow` |
| android: `auth/GoogleSignIn.kt` | Credential Manager, then Firebase |
| android: `nav/Route.kt` | The guard as a pure function |

## Check yourself

- Why must the guest's cart be read before switching accounts?
- Which error code tells you the account already exists?
