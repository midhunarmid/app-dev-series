# Session 34: Cloud Firestore: data modeling

**Goal:** Model orders from the screens: items embedded, owner on the order, one query per screen. Typed, tolerant converters on both platforms.

Slides: deck 34. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 33's solution.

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

1. List the screens and the query each needs.
2. Decide embed, subcollection or top-level for each piece of related data.
3. Seed documents into the emulator (`npm run seed` in `../backend`, or write your own).
4. Write the converters: Flutter `withConverter`, or a Kotlin data class with defaults.
5. Count the reads per screen in the Emulator UI's requests view.

**You're done when** every screen loads with one query, and you can say how many reads each costs.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/orders/order.dart` | Domain model, `OrderStatus.fromWire` (unknown → `unknown`) |
| flutter: `lib/orders/order_doc.dart` | Tolerant reading, exact writing; `createFields` match the rules |
| android: `orders/OrderDoc.kt` | DTO with defaults, `@DocumentId`, `@ServerTimestamp`, `toDomain()` |
| backend: `seed/seed.ts` | 25 orders, including `on_hold`, missing notes, and missing ETAs |

## Check yourself

- Why is the order number a field and not the document ID?
- Which of today's copies are snapshots that must never be updated?
