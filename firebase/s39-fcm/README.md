# Session 39: Push notifications with FCM

**Goal:** “Your order has shipped”, from the status trigger, shown in every app state, with taps that open the right order.

Slides: deck 39. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 38's solution.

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

There is no FCM emulator. Unit tests cover links and tokens; the backend tests read the `_sent` collection. To see real notifications, use a dev project of your own and the console's test message.

Note: firebase_messaging 17 adds `register()`/`onRegistered` (Firebase Installation IDs) and deprecates the token calls. This session keeps tokens, matching the backend and Android; the idea is the same.

## Exercise (from the deck)

1. A “Tell me when it ships” button that asks for permission in context.
2. Save tokens under the user, follow refreshes, delete them on sign-out.
3. Show notifications in the foreground (the warm-up fix).
4. Open the order from a cold start and from the background.
5. Send from the trigger, tested with the recording sender in the emulator.

**You're done when** the notification shows with the app open, in the background and killed, and every tap opens that order.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/push/push_service.dart` | Channel, `onMessage` → local notification, taps |
| flutter: `lib/push/push_links.dart` | Only our domain, only known paths |
| android: `push/OrdersMessagingService.kt` | `onMessageReceived` → session 18's notifier |
| android: `MainActivity.kt` | `singleTop` + `onNewIntent`: taps while open |
| backend: `functions/src/orders/notify.ts` | Multicast, `collapseKey`/`tag`, pruning dead tokens |

## Check yourself

- Which row of the app-state table is the warm-up?
- Why does the server check the user's preference, not just the device?
