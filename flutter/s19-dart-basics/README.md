# Session 19 — Dart for experienced developers

**Goal:** write Dart that looks like Dart, not Kotlin with semicolons. Plain Dart, no Flutter:
you can run it anywhere, even in DartPad.

## Run it

```bash
cd starter      # or solution
dart pub get
dart test
dart analyze
```

The starter's tests fail until you finish the TODOs.

## Exercise (from the deck)

1. Model an order: required named parameters, final fields, a named constructor.
2. Add a sealed state and a switch expression that describes it.
3. Parse JSON safely with if-case patterns; return null on bad shapes.
4. Load two things in parallel with `.wait` and a timeout.
5. Move heavy work: parse a big list with `Isolate.run`.

**You're done when** there's no `late`, no `!`, every switch is exhaustive, and bad JSON returns
null instead of throwing.

## Walkthrough of the solution (`solution/lib/orders.dart`)

| Feature | Where |
|---|---|
| Named constructor, initializer-list `assert`, value equality | `Money` |
| Required named parameters, honest nullability | `Order` |
| Sealed class + switch expression with patterns and a `when` guard | `OrdersState`, `describe()` |
| if-case pattern for tolerant parsing | `parseOrder()` |
| Records | `summarise()`, `loadDashboard()` |
| Parallel futures with `.wait` | `loadDashboard()` |
| `Isolate.run` and null-aware collection elements | `parseManyInBackground()` |

```dart
String describe(OrdersState state) => switch (state) {
      Loading() => 'Loading…',
      Loaded(orders: []) => 'No orders yet',
      Loaded(:final orders) when orders.length == 1 => '1 order',
      Loaded(:final orders) => '${orders.length} orders',
      Failed(offline: true) => 'You are offline',
      Failed() => 'Something went wrong',
    };
```

## Check yourself

- Add a fourth `OrdersState` subtype. What does the compiler say about `describe()`?
- Remove `==` from `Money`. Which test fails, and why?
