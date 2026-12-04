# Session 40: Crashlytics and Performance Monitoring

**Goal:** Every uncaught error reaches Crashlytics, readable in release builds; unexpected errors are reported, expected ones aren't; the operations users wait for are traced.

Slides: deck 40. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 39's solution.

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

1. Add Crashlytics: Flutter's two handlers, or the Android plugin.
2. Record unexpected errors in `safeCall`, but not offline ones.
3. Add context: user ID, a few keys, logs at key actions.
4. Make a release build readable: the R8 mapping, or Dart symbols uploaded.
5. A custom trace around loading orders.

**You're done when** a crash in a release build shows real class and method names, and `load_orders` appears in Performance.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/main.dart` | `FlutterError.onError`, `PlatformDispatcher.onError`, off in debug |
| flutter: `lib/telemetry/error_reporter.dart` | `ErrorReporter`, `safeCall`, `traced()` |
| android: `app/build.gradle.kts` | Crashlytics and Perf plugins; R8 on in release |
| android: `telemetry/ErrorReporter.kt` | `safeCall` that never swallows cancellation |
| android: `orders/OrdersRepository.kt` | `trace("load_orders") { ... }` |

## Check yourself

- Why is the mapping file useless for yesterday's build?
- Why isn't “offline” a non-fatal worth recording?
