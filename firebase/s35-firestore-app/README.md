# Session 35: Firestore in the app

**Goal:** A live order list that stops listening when hidden, a status filter with its composite index, cursor pagination, sync state, and a stock-checking transaction.

Slides: deck 35. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 34's solution.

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

1. Make the list live from the repository, and stop the listener when the screen is hidden.
2. Add the status filter, and its composite index in `../backend/firestore.indexes.json`.
3. Paginate older orders with cursors after the first, live page.
4. Show “Waiting to sync” and an offline banner from snapshot metadata.
5. Place an order in a transaction that checks stock, with a test.

**You're done when** editing an order in the Emulator UI updates the app instantly, and the filter's index is in the indexes file.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/orders/orders_repository.dart` | `watchMine`, `watchByStatus`, `page` (cursors), `placeOrder` (transaction) |
| flutter: `lib/orders/orders_providers.dart` | `StreamProvider.autoDispose`: listen only while watched |
| android: `orders/OrdersRepository.kt` | `snapshots(MetadataChanges.INCLUDE)` mapped to domain models |
| android: `orders/OrdersViewModel.kt` | `flatMapLatest` on user and filter, `WhileSubscribed(5_000)` |
| backend: `firestore.indexes.json` | The warm-up's index, in git, deployed with the code |

## Check yourself

- Why didn't the emulator complain about the missing index?
- Why is only the first page live?
