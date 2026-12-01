# Session 25 — Local storage in Flutter

**Goal:** fix the warm-up (a refresh token in shared_preferences, in plain text, in backups) and
make the orders app offline-first with Drift. `starter/` is session 24's solution.

## Run it

```bash
node ../../mock-server/server.js
cd solution
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d windows          # stop the mock server: saved orders stay, with a message
flutter test                    # uses real SQLite in memory
```

## Exercise (from the deck)

1. Move the token: `TokenStore` with flutter_secure_storage; access token in memory only.
2. Add Drift: an orders table, `watchAll()` and `replaceAll()`.
3. Repository: `watch()` from Drift; `refresh()` writes into Drift.
4. Screen: stream the state; pull to refresh; a message when offline.
5. Prove it: stop the server, restart the app, then start the server again.

**You're done when** the app opens with saved orders while offline, and the refresh token is only
in secure storage.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `data/token_store.dart` | The warm-up fix: secure storage for the refresh token, memory for the access token, `clear()` on logout. |
| `data/settings_repository.dart` | `SharedPreferencesAsync`, keys in one place, tolerant of old values. |
| `db/database.dart` | Drift table with an index; `watchAll()` stream; `replaceAll()` in one transaction, keeping local favourites. |
| `data/offline_orders_repository.dart` | Screens read the DB; the network only writes into it. |
| `state/riverpod_orders.dart` | A `StreamNotifier` over the DB stream; refresh in the background. |
| `test/offline_test.dart` | `NativeDatabase.memory()` + `DioAdapter`: "the train test" as a unit test. |

## Check yourself

- Remove `transaction(...)` from `replaceAll`. What could the stream emit during a refresh?
- Where else should `TokenStore.clear()` be called besides logout?
