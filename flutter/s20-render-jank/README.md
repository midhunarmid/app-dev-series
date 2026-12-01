# Session 20 — How Flutter renders: the list that stutters

**Goal:** find out why a product list stutters after a sale countdown was added, prove it, and
fix it with one structural change.

## Run it

```bash
cd starter
flutter pub get
flutter run --profile        # on a real device if you can; then open DevTools
flutter test                 # fails in the starter: rows rebuild every second
```

In DevTools, open the **Performance** view and turn on **Track widget builds**. Every second,
all visible `ProductRow`s rebuild, and each one runs a slow price formatter.

## Exercise (from the deck)

1. Build the warm-up app (it's `starter/`).
2. Profile it: rebuild counts and frame times.
3. Push state down: extract `SaleCountdown` into its own `StatefulWidget`.
4. Add `const` and keys: `ValueKey` on rows.
5. Fix a layout error: remove `Expanded` around the list, read the error, put it back.

**You're done when** the test passes: only the countdown rebuilds each second.

## What the solution changes

| Problem in the starter | Fix in the solution |
|---|---|
| `setState` in the screen rebuilds everything | `SaleCountdown` owns its own timer |
| `formatPrice` runs in `build()` | Formatted once, in the `Product` constructor |
| `ListView(children: [...])` builds all 300 rows | `ListView.builder` with `itemExtent` |
| No keys, no `const` | `ValueKey(product.id)`, `const` everywhere the linter suggests |

## Check yourself

- Why is `late final Timer _timer` acceptable here, when session 19 warned against `late`?
- Remove `_timer.cancel()`. What does the test report when the widget is disposed?
