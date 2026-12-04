# The orders backend (sessions 32–43)

The finished backend for the Firebase module. Each session's README says which part to read.

| Path | What | Session |
|---|---|---|
| `firebase.json`, `.firebaserc` | Emulator ports; the `demo-orders` project | 32 |
| `firestore.rules` | Who may read and write what; validated writes | 36, 37, 42 |
| `firestore.indexes.json` | Composite indexes, deployed with the code | 35 |
| `storage.rules` | Owner, size and type for order photos | 37 |
| `functions/src/orders/cancel.ts` | Callable: cancel unless shipped | 38 |
| `functions/src/orders/place.ts` | Callable: checkout with server prices, App Check | 38, 42 |
| `functions/src/orders/events.ts` | Trigger: status events, then the shipped push | 38, 39 |
| `functions/src/orders/refund.ts` | Trigger: one refund and one email, however often it runs | 38 |
| `functions/src/orders/notify.ts` | FCM multicast, pruning dead tokens | 39 |
| `functions/src/users/cleanup.ts` | Account deletion: delete data, anonymise orders | 33, 38 |
| `functions/src/storage/sweep.ts` | Nightly: delete orphaned photos | 37 |
| `seed/seed.ts` | Users, products and orders for the emulators | 34 |
| `tests/` | 39 tests against the emulators | 36–38 |

## Run it

```bash
npm ci && npm --prefix functions ci
npm run emulators        # builds functions, starts auth, firestore, storage, functions + UI
npm run seed             # in another terminal
npm run test:emulators   # starts the emulators, runs vitest, stops them
```

Java 21 is needed for the emulators. On Windows with Android Studio:
`$env:JAVA_HOME="C:\Program Files\Android\Android Studio\jbr"`.

## Things that only work locally

- There's no FCM emulator: in the emulator, `notify.ts` records messages in a `_sent`
  collection instead of sending them, so tests can assert what would have been sent.
- `payments.ts` is a fake provider that honours idempotency keys, like a real one.
- `functions/.secret.local` holds an emulator-only placeholder. Real projects use
  `firebase functions:secrets:set PAYMENTS_API_KEY`.
- `placeOrder` only enforces App Check outside the emulator, because the emulators don't
  issue App Check tokens.
