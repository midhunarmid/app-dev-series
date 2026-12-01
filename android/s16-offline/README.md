# Session 16 — Local data and offline-first

**Goal:** pass the "train test": the app opens instantly with saved orders and a banner when
offline, and refreshes by itself when the connection returns. `starter/` is session 15's solution.

## Run it

1. `node ../../mock-server/server.js`, run the app, let it load.
2. Turn on airplane mode, force-stop the app, and open it again. Orders are still there, with a banner.
3. Turn the network back on and pull to refresh (or reopen).

## Exercise (from the deck)

1. Add Room: `OrderEntity`, a DAO with a `Flow` query, and the database.
2. Read from Room only: the repository's `orders()` returns the DAO's flow.
3. Refresh into Room: fetch, then replace inside a transaction.
4. Show status: refreshing, an offline banner, the last error.
5. Test it: a repository test, then airplane mode on a device.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `db/OrderEntity.kt` | Entity with an index on `placedOnEpochDay`; `exportSchema = true` (schemas land in `app/schemas`, commit them). |
| `db/OrderDao.kt` | `observeAll(): Flow<...>`; `@Transaction replaceAll()` so the list never flashes empty. |
| `data/OfflineFirstOrdersRepository.kt` | Screens read Room; `refresh()` writes the network result into Room. |
| `data/Connectivity.kt` | `callbackFlow` around `ConnectivityManager`, unregistered in `awaitClose`. |
| `test/.../OfflineFirstOrdersRepositoryTest.kt` | A `FakeOrderDao` so the repository is tested on the JVM; "going offline keeps the saved orders". |

## Check yourself

- Remove `@Transaction` from `replaceAll`. What might a user see during a refresh?
- Why does `replaceAll` keep rows where `pending = 1`? (Session 18 answers it.)
