# Session 13 — Navigation in Compose

**Goal:** add a detail screen with type-safe routes, read arguments in the ViewModel, and open
an order from a deep link with a sensible back stack. `starter/` is session 12's solution.

## Exercise (from the deck)

1. Add type-safe routes: `Orders` and `OrderDetail(orderId)`.
2. Navigate with lambdas: no screen or row receives the `NavController`.
3. Read the ID in the ViewModel, from `SavedStateHandle`.
4. Add a deep link: `navDeepLink<OrderDetail>` plus an intent filter.
5. Test back from everywhere.

```bash
adb shell am start -a android.intent.action.VIEW -d "https://shop.example.com/order/1002"
adb shell am start -a android.intent.action.VIEW -d "https://shop.example.com/order/banana"
```

**You're done when** the link opens order 1002 directly, back goes to the list, and the
"banana" link shows a not-found message instead of crashing.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `navigation/Routes.kt` | `@Serializable data object Orders`, `data class OrderDetail(val orderId: String)`. |
| `navigation/AppNavHost.kt` | The only place that knows the `NavController`. Deep link with `navDeepLink<OrderDetail>(basePath = ...)`. |
| `ui/detail/OrderDetailViewModel.kt` | Reads the route from `SavedStateHandle` (so it survives process death); a `NotFound` state for bad IDs. |
| `data/OrdersRepository.kt` | `AppGraph`: one shared repository, so list and detail agree. Session 17 replaces it with Hilt. |
| `AndroidManifest.xml` | `autoVerify` intent filter for `https://shop.example.com/order`. Without `assetlinks.json` on a real domain you'll get a chooser, which is fine in class. |

## Check yourself

- Pass the whole `Order` instead of the ID. What breaks when you open the deep link?
- Remove `launchSingleTop = true` and double-tap a row quickly. How many detail screens are stacked?
