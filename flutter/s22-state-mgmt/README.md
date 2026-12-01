# Session 22 — State management compared

**Goal:** build the same feature (orders with favourites) with Riverpod and with a Cubit, test
both against the same fake, and compare. `starter/` is session 21's solution.

## Run it

```bash
cd solution
flutter pub get
flutter run                                  # Riverpod version
flutter run --dart-define=STATE=cubit        # Cubit version
flutter test
```

## Exercise (from the deck)

1. Share the repository: one `OrdersRepository` and one fake, used by both.
2. Version A, Riverpod: `AsyncNotifier`, `ConsumerWidget`, a switch on `AsyncValue`.
3. Version B, Cubit: sealed states, `BlocBuilder`.
4. Test both: `ProviderContainer` overrides, and `blocTest`.
5. Compare: lines of code, clarity, which tests were easier.

**You're done when** both versions pass the same tests: loads, toggles a favourite, and fails
gracefully when offline.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `data/orders_repository.dart` | The shared interface, an in-memory implementation, and `OrdersView` (value equality). |
| `state/riverpod_orders.dart` | `ordersRepositoryProvider` (overridable) and an `AsyncNotifier` with an optimistic toggle. |
| `state/orders_cubit.dart` | Sealed states with `==`, `emit`, and the `ParallelWaitError` gotcha (below). |
| `ui/orders/orders_screens.dart` | The two screens side by side: `ref.watch` vs `BlocBuilder`. |
| `test/state_test.dart` | One fake, the same behaviours, tested both ways. |

### A gotcha this code caught

`(a(), b()).wait` throws a **`ParallelWaitError`** when either future fails. It isn't an
`Exception`, so `on Exception catch` doesn't catch it. The "emits failed when offline" test failed
until the Cubit handled it explicitly.

## Check yourself

- Remove `==` from `OrdersLoaded`. What does `blocTest` report?
- In Riverpod, why does the callback use `ref.read` and the build method `ref.watch`?
