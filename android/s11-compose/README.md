# Session 11 — Jetpack Compose fundamentals

**Goal:** build an order history screen in Compose: rows, a lazy list, a Scaffold, and previews.
This is the first version of the orders app that grows through sessions 12–18.

## Run it

Open `starter/` (or `solution/`) in Android Studio and run the `app` configuration.
From a terminal: `./gradlew testDebugUnitTest assembleDebug`.

## Exercise (from the deck)

1. Write `OrderRow`: badge, title and date in the middle, price on the right.
2. Build `OrderList`: a `LazyColumn` with a header and keyed items.
3. Wrap it in a `Scaffold` with a top bar and FAB, and apply the inner padding.
4. Add three previews: light, dark, and font scale 1.8.
5. Fix what breaks: long titles, large fonts, an empty list.

**You're done when** the screen shows a scrolling, keyed list with a header, and previews
render in light, dark and large font.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `model/Order.kt` | `Money` stores minor units and a `Currency`, never a `Double`. |
| `ui/orders/OrderRow.kt` | Fixed ends, `Modifier.weight(1f)` in the middle, `maxLines = 1` with an ellipsis. Takes a `modifier` and applies it once, to the root. |
| `ui/orders/OrdersScreen.kt` | `Scaffold` slots; `Modifier.padding(padding)` on the content; `items(orders, key = { it.id })`; an empty state. |
| `ui/theme/Theme.kt` | Colour roles from a scheme, optional dynamic colour on Android 12+. |

```kotlin
Row(
    modifier = modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 12.dp),
    horizontalArrangement = Arrangement.spacedBy(12.dp),
    verticalAlignment = Alignment.CenterVertically,
) {
    StatusBadge(order)
    Column(Modifier.weight(1f)) { /* title and date */ }
    Text(order.total.format(), fontWeight = FontWeight.Bold)
}
```

## Check yourself

- Remove `key = { it.id }`. What would go wrong once rows hold state? (Session 12 shows it.)
- Swap `.clip()` and `.background()` in `StatusBadge`. Why does the corner change?
- Comment out `Modifier.padding(padding)`. Where does the header go?
