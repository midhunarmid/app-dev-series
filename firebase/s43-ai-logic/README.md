# Session 43: Firebase AI Logic

**Goal:** An order assistant that only says what the data says: grounded prompts, structured output, facts checked in code, protected and switchable.

Slides: deck 43. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 42's solution.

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

The model needs a real project with AI Logic enabled; the emulators don't run Gemini. The tests use a fake model, so they run anywhere.

## Exercise (from the deck)

1. Call the model through AI Logic, with the model name from Remote Config.
2. Ground it: minimal order data inside `<order>` tags, plus the rules.
3. Structure it: a JSON schema with `answer`, `knownEta`, `needsSupport`.
4. Check it: drop invented dates and refund promises; offer support instead.
5. Protect it: App Check, limited-use tokens, and the `assistant_enabled` kill switch.

**You're done when** asking about an order with no delivery date never produces a date, an injected note can't get a refund promise, and the flag turns the assistant off.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/assistant/order_assistant.dart` | Rules, `forAssistant`, `GeminiAssistantModel`, `check()` |
| flutter: `test/order_assistant_test.dart` | The eval set: warm-up, real ETA, injection, minimal prompt |
| android: `assistant/OrderAssistant.kt` | The same, as plain Kotlin |
| android: `assistant/GeminiAssistantModel.kt` | `Firebase.ai(...)` with a response schema |

## Check yourself

- Why does the check compare `knownEta` with the order instead of trusting the schema?
- What's the worst an injected note can do here, and why?
