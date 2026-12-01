# Session 23 — Navigation with go_router

**Goal:** fix both warm-up bugs with one redirect: after logging out, back must not reveal account
pages; and a logged-out deep link to `/orders/1002` must go to login, then on to the order.
`starter/` is session 22's solution.

## Run it

```bash
cd solution
flutter pub get
flutter run -d chrome          # try typing /orders/1002 and /orders/banana in the address bar
flutter test
```

Deep link on Android (logged out, then log in):

```bash
adb shell am start -a android.intent.action.VIEW -d "https://shop.example.com/orders/1002"
```

## Exercise (from the deck)

1. Define routes: orders with an `:id` sub-route, profile, login.
2. Add a shell: `StatefulShellRoute` with two branches and the adaptive bar/rail.
3. Write the redirect: logged-out users to `/login?from=…`; back after login.
4. Fire a deep link, logged out, to `/orders/1002`.
5. Log out and press back. You should never see account pages.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `router.dart` | `buildRouter(auth)`: `refreshListenable`, the redirect with `from`, `StatefulShellRoute.indexedStack`, `errorBuilder`. |
| `auth/auth_controller.dart` | A `ChangeNotifier` the router listens to. |
| `ui/app_shell.dart` | Session 21's adaptive shell, now driven by `StatefulNavigationShell.goBranch`. |
| `ui/orders/order_detail_route.dart` | The ID comes from the URL; a bad ID shows "not found". |
| `ui/orders/orders_page.dart` | Narrow: `context.go('/orders/$id')`. Wide: select only. |
| `test/router_test.dart` | One regression test per warm-up bug. |

## Check yourself

- Change `context.go` to `context.push`. What does back do after a deep link now?
- Remove `refreshListenable`. Which test fails, and why?
