# Session 21 — Layouts and responsive UI

**Goal:** fix the warm-up's "stretched phone app": change the *structure* between phone and
tablet, not just the size. This orders app is the base for sessions 22–25.

## Run it

```bash
cd starter          # or solution
flutter pub get
flutter run -d chrome     # or -d windows: drag the window edge across 600 and 840 px
flutter test
```

The starter's adaptive tests fail until you finish the TODOs.

## Exercise (from the deck)

1. Define size classes once: one enum, one function.
2. Adaptive shell: `NavigationBar` when compact, `NavigationRail` otherwise.
3. List-detail: two panes from 840 px, navigation below it.
4. Readable content: cap the detail's text width; directional padding.
5. Stress test: resize the window, 200% text, dark mode, right-to-left.

**You're done when** resizing from phone to tablet width swaps bar for rail, shows two panes,
and never loses the selected order.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `ui/window_size.dart` | Size classes from width with a relational-pattern `switch`; `MediaQuery.sizeOf`. |
| `ui/app_shell.dart` | One list of destinations, one selected index, bar or rail. |
| `ui/orders/orders_page.dart` | `LayoutBuilder` decides; `OrderList` only reports taps (`onOpen`). |
| `ui/orders/order_detail.dart` | `ConstrainedBox(maxWidth: 680)`, `SafeArea`, `EdgeInsetsDirectional`. |
| `ui/theme.dart` | `ColorScheme.fromSeed` and a `BrandColors` `ThemeExtension`. |
| `test/adaptive_test.dart` | Setting `tester.view.physicalSize` to test each layout. |

## Check yourself

- Why does the detail pane use `LayoutBuilder` and the shell use `MediaQuery.sizeOf`?
- Move `selectedId` into the detail pane. What happens when the window crosses 840 px?
