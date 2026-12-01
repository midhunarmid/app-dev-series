# Session 26 — Platform channels and native interop

**Goal:** call Kotlin (and Swift) from Flutter when no plugin exists: a `MethodChannel` for the
battery level, an `EventChannel` for charging status, and Dart tests that need no device.

## Run it

```bash
cd starter          # or solution
flutter pub get
flutter run         # on an Android emulator or device
flutter test        # mocks the channel: no device needed
```

The starter's tests fail until the Dart wrapper handles errors.

## Exercise (from the deck)

1. MethodChannel: `getLevel` in Kotlin (and Swift if you have a Mac).
2. EventChannel: charging status, with cleanup in `onCancel`.
3. Wrap it: a `Battery` class; handle both exception types.
4. Test in Dart: mock the messenger for success and failure.
5. Stretch: rewrite `getLevel` with Pigeon (`pigeons/battery_api.dart`).

**You're done when** Dart shows the battery level and live charging status, and tests pass
without a device.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `lib/battery.dart` | Channel names, `PlatformException` vs `MissingPluginException`, a `distinct()` stream. |
| `android/.../MainActivity.kt` | `setMethodCallHandler` replying exactly once; `ChargingHandler` registering in `onListen`, unregistering in `onCancel`. |
| `ios/Runner/AppDelegate.swift` | The same contract in Swift; iOS gives 0.0–1.0, converted to a percentage. |
| `lib/main.dart` | `mounted` check after `await`; `StreamBuilder` owns the subscription. |
| `test/battery_test.dart` | `setMockMethodCallHandler` for success, native error, and no handler. |
| `pigeons/battery_api.dart` | The typed version: one definition, generated Dart, Kotlin and Swift. |

## Check yourself

- Call `result.success()` twice in Kotlin. What happens?
- Forget `unregisterReceiver` in `onCancel`. How would you notice in production?
