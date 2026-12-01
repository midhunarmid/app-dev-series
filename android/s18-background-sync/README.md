# Session 18 — Background work and notifications: syncing the outbox

**Goal:** changes made offline sync by themselves when the network returns, even after the app is
force-stopped. `starter/` is session 17's solution.

## Run it

1. `node ../../mock-server/server.js`, run the app, let it load.
2. Airplane mode on. Tap a few hearts. Force-stop the app from Settings.
3. Airplane mode off. Within a minute the changes reach the server, with the app still closed.
4. Watch it in Android Studio: **App Inspection → Background Task Inspector**.

To see the failure notification, return a 422 from the mock server's favourite endpoint (or point
`API_URL` somewhere that returns 4xx), and grant notification permission on Android 13+.

## Exercise (from the deck)

1. Write `SyncWorker`: flush the outbox; retry when offline.
2. Enqueue unique work: network constraint, exponential backoff.
3. Show sync status (stretch): observe the outbox count, show "Waiting to sync".
4. Notify on failure: a low-importance channel, deep link to the item.
5. Prove it survives: airplane mode, edit, force-stop, reconnect.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `db/OrderEntity.kt` | `OutboxEntity`; database version 2 with an `AutoMigration(1 → 2)` from the exported schema. |
| `db/OrderDao.kt` | `@Transaction favouriteWithOutbox()`: the change and its outbox entry are saved together. |
| `sync/OutboxFlusher.kt` | Plain, testable logic: oldest first, `Idempotency-Key`, poison entries removed. |
| `sync/SyncWorker.kt` | `@HiltWorker` glue, plus `WorkManagerSyncRequester` with `enqueueUniqueWork`. |
| `sync/SyncNotifier.kt` | Channel creation, permission check, a stable notification ID, a deep-link `PendingIntent`. |
| `OrdersApp.kt` + manifest | `Configuration.Provider` with `HiltWorkerFactory`; the default initializer removed. |

## Check yourself

- Why does the flusher stop at the first temporary failure instead of skipping to the next entry?
- What would happen without the `Idempotency-Key` if the response were lost and the worker retried?
