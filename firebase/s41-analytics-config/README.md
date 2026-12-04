# Session 41: Analytics, Remote Config and A/B testing

**Goal:** A typed event catalogue, typed flags with safe defaults, and a kill switch that reaches running apps in seconds (the warm-up took twelve hours).

Slides: deck 41. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 40's solution.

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

Remote Config and Analytics have no emulator. The flag logic is tested with fakes; to flip a flag for real, use a dev project of your own.

## Exercise (from the deck)

1. An event catalogue: five events, typed, behind an interface.
2. Check them in DebugView on your device.
3. A `new_checkout` flag, off by default, in a typed class.
4. Real-time updates, read through a stream, so open screens react.
5. Plan an A/B test on paper: hypothesis, variants, one goal metric, duration.

**You're done when** flipping the flag in the console changes a running app within a minute, and your events appear in DebugView.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/telemetry/analytics.dart` | Sealed event catalogue, consent |
| flutter: `lib/flags/feature_flags.dart` | Defaults, 1-hour fetch interval, `onConfigUpdated` → activate |
| flutter: `lib/orders/orders_screen.dart` | “Order green tea”: new checkout behind the flag |
| android: `flags/FeatureFlags.kt` | `configUpdates` → activate → `StateFlow` |
| android: `flags/CheckoutEntryViewModel.kt` | The kill switch test from the deck |

## Check yourself

- Which four things stacked up to make twelve hours?
- Why does the flag clamp `orders_page_size`?
