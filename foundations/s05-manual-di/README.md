# Session 5 — Dependency injection from first principles

**Goal:** hand-wire a small object graph, with no framework, so Hilt and Riverpod make sense later.

## Run it

```bash
cd starter         # or solution
./gradlew test     # Windows: .\gradlew.bat test
```

Plain Kotlin on the JVM: no Android needed.

## Exercise (from the deck)

`starter/src/main/kotlin/Checkout.kt` has a `CheckoutService` that creates its own payment
client, uses a global analytics singleton, and reads the real clock. You can't test it without a
real payment server.

1. Give every class its dependencies through its constructor; extract interfaces where useful.
2. Write an `AppContainer` that builds the graph once: singletons for shared things, factories for the rest.
3. Write tests with fakes: an approved payment, a declined payment, a fixed `Clock`.

**You're done when** `CheckoutService` is tested without any network, and the container is the
only place that knows concrete classes.

## Walkthrough of the solution

| Starter | Solution |
|---|---|
| `private val payments = HttpPaymentClient()` | `payments: PaymentClient` in the constructor |
| `object Analytics` (global, shared between tests) | `interface Analytics`, passed in |
| `Instant.now()` hidden inside | `Clock` passed in; tests use `Clock.fixed(...)` |
| Nothing wires the app | `AppContainer`: lazy singletons, a `checkoutService()` factory |

## Check yourself

- Which lines in `AppContainer` would Hilt generate for you in session 17?
- Why is a fake better than a mock for `PaymentClient` here?
