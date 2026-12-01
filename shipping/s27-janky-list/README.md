# Session 27 — Performance: profile a slow screen and fix it

**Goal:** the "provided janky list" from the deck's exercise. Measure it, find the cause with a
tool, change one thing, and measure again.

| Track | Starter (slow) | Solution (fixed) |
|---|---|---|
| Android | `android/starter` | `android/solution` |
| Flutter | `../../flutter/s20-render-jank/starter` | `../../flutter/s20-render-jank/solution` |

Both Android projects show 2,000 orders (the session 12 orders app, with a longer list).

## Run it (Android)

```bash
cd android/starter
./gradlew installRelease     # or installDebug, then profile it as a profileable build
```

Measure on a **real device**, in a **release or profileable build**. Debug builds of Compose are
much slower and will mislead you.

## Exercise (from the deck)

1. **Measure first.** Scroll the list top to bottom three times. Record frame times with
   `adb shell dumpsys gfxinfo com.example.orders` (look at "Janky frames" and the 90th/99th percentile),
   or the Android Studio profiler's "Capture System Activities".
2. **Find the cause.** Layout Inspector → turn on recomposition counts. Which composables
   recompose on every scroll frame? The CPU profiler: where does main-thread time go?
3. **Change one thing.** Rebuild. **Measure again** with the same steps. Write down both numbers.
4. Repeat for the next cause.

**You're done when** you have before and after numbers and can say which change moved them.

## What's wrong in the starter (spoilers)

All three are in `ui/orders/OrdersScreen.kt`:

| # | Problem | Seen in | Fix in the solution |
|---|---|---|---|
| 1 | Reads `firstVisibleItemScrollOffset` in composition, so the screen recomposes on every scrolled pixel | Recomposition counts climb while scrolling | `derivedStateOf { … }`: recompose only when "scrolled" flips |
| 2 | Sorts 2,000 rows with a slow key on every recomposition | CPU profiler: `slowSortKey` on the main thread | `remember(state.rows) { … }`, or better, sort in the ViewModel |
| 3 | `items(sorted)` without keys | Row state and animations attach to positions | `items(sorted, key = { it.order.id })` |

For Flutter, the s20 README walks through the same loop with DevTools: rebuild counts,
`const` widgets, `ListView.builder`, and moving work out of `build`.

## Check yourself

- Why is fix 1 worth more than fix 2 on a fast phone, and the other way round on a slow one?
- Which of the three would a Macrobenchmark catch in CI, and which only a human would notice?