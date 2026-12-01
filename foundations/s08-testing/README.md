# Session 8 — Testing strategy that pays off

**Goal:** write tests for an existing ViewModel: fast, readable, one behaviour each, with a fake
instead of a mock.

## Run it

```bash
cd starter
./gradlew test     # Windows: .\gradlew.bat test   (no tests yet: that's your job)
```

## Exercise (from the deck)

`CartViewModel` (in `src/main/kotlin/Cart.kt`) loads a cart, changes quantities and applies
discount codes. It works. Prove it:

1. Write a `FakeCartRepository`: configurable items, failure, and valid codes.
2. Use `runTest` and pass the test scope in, so coroutines run on virtual time.
3. One test per behaviour, named after what the user sees: loads, can't load, valid code,
   unknown code, quantity change, quantity zero removes the item.
4. Arrange, act, assert. Keep shared setup in small functions, not hidden fields.

**You're done when** six behaviours are covered and the whole suite runs in under a second.

## Walkthrough of the solution (`solution/src/test/kotlin/CartViewModelTest.kt`)

- `FakeCartRepository` has real (simplified) behaviour, so tests check **outcomes**, not calls.
- `loadedCart()` is the shared "arrange" step: readable, and every test still says what it needs.
- Assertions check what the user would see: totals, messages, items.

## Check yourself

- Rewrite one test with a mocking library that verifies `discountFor` was called. Which version
  breaks if you add caching to the repository?
- What would you test at the UI level instead, and why only a few of those?
