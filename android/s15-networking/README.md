# Session 15 — Networking with Retrofit and Kotlin serialization

**Goal:** load orders from a real HTTP API, parse tolerantly, and turn failures into outcomes
the UI understands. `starter/` is session 14's solution.

## Run it

1. Start the mock server: `node ../../mock-server/server.js`
2. Run the app on an **emulator** (it calls `http://10.0.2.2:8080`, your machine as seen from the emulator).
3. Open order **A-1003**: its status is `on_hold`, which the app has never heard of.
4. Open order **A-1001** and tap *Cancel order*: the server answers **409**.

## Exercise (from the deck)

1. Write DTOs and a shared `Json` config: defaults, an `Unknown` enum value, `ignoreUnknownKeys`.
2. Map to domain models: `Money`, and a nullable mapper that drops unusable orders.
3. Add `safeCall`: a sealed result, cancellation rethrown.
4. Test with `MockWebServer`.
5. Replay the incident: `on_hold` and an extra field. Nothing crashes.

**You're done when** tests prove an unknown status, an unknown field, a 409 and no network each
produce the right outcome.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `network/Dtos.kt` | `AppJson` (`ignoreUnknownKeys`, `coerceInputValues`); `OrderStatusDto.Unknown` as the default. |
| `network/OrderMapper.kt` | `OrderDto.toDomain(): Order?`: exhaustive `when`, `Unknown` becomes `Processing`. |
| `network/SafeCall.kt` | `NetResult` and `safeCall { }`; `CancellationException` is rethrown. |
| `network/OrdersApi.kt` | Retrofit interface, one `OkHttpClient`, an app-version header interceptor, debug-only logging. |
| `data/OrdersRepository.kt` | `cancel()` maps 409 to `CancelOutcome.AlreadyShipped`. |
| `res/xml/network_security_config.xml` | Cleartext allowed for `10.0.2.2` only. |
| `test/.../NetworkOrdersRepositoryTest.kt` | The regression tests for the warm-up incident. |

## Check yourself

- Remove `coerceInputValues = true`. Which test fails, and with what exception?
- Change `catch (e: IOException)` to `catch (e: Exception)` and put it first. What breaks when a screen closes mid-request?
