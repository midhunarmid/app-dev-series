# Session 12 — State in Compose

**Goal:** make the order screen interactive, and put each piece of state in the right home.
`starter/` is session 11's solution.

## Exercise (from the deck)

1. Hoist a search box: a stateless `SearchBox`, with the query in the ViewModel.
2. Add favourites: track them **by order ID** and combine them into the UI state.
3. Split route and screen; preview the screen with loading and empty states.
4. Show a snackbar: message in state, `LaunchedEffect`, then mark it shown.
5. Break it on purpose: rotate, scroll, and kill the process (`adb shell am kill com.example.orders`).

**You're done when** the search survives rotation, hearts stay with their order, and the
snackbar shows exactly once.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `data/OrdersRepository.kt` | Favourites are a `Set<String>` of IDs, so they can't move rows. |
| `ui/orders/OrdersViewModel.kt` | One `OrdersUiState`; `combine(...).stateIn(WhileSubscribed(5_000))`; the query lives in `SavedStateHandle`, so it survives process death. |
| `ui/orders/OrdersScreen.kt` | `OrdersRoute` is the only thing that knows the ViewModel; `OrdersScreen` is stateless. `LaunchedEffect(state.message)` shows the snackbar, then calls `onMessageShown()`. |
| `ui/orders/OrderRow.kt` | State in (`isFavourite`), events out (`onToggleFavourite`). |
| `test/.../OrdersViewModelTest.kt` | How to test a `WhileSubscribed` StateFlow: collect in `backgroundScope`, assert on `state.value`. |

```kotlin
private val query = saved.getStateFlow(KEY_QUERY, "")

val state = combine(repo.orders(), repo.favourites(), query, message) { orders, favs, q, msg ->
    OrdersUiState(rows = orders.filter { ... }.map { OrderRowUi(it, it.id in favs) }, ...)
}.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), OrdersUiState())
```

## Check yourself

- Move the query into `remember { mutableStateOf("") }` in the screen. What happens on rotation?
- Replace the message-in-state with a `Channel`. Can you make the snackbar show twice?
- Why does the test collect in `backgroundScope` instead of reading `state.value` directly?
