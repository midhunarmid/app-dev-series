# Session 24 — Networking and JSON in Flutter

**Goal:** load orders from the mock server with Dio, parse them with generated code that
tolerates missing fields and unknown values, and turn errors into a sealed result.
`starter/` is session 23's solution.

## Run it

```bash
node ../../mock-server/server.js                       # in another terminal
cd solution
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome                                    # or windows
flutter run --dart-define=API_URL=http://10.0.2.2:8080   # Android emulator
flutter test
```

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so `flutter test` works
without running build_runner first. Regenerate after changing an annotated class.

## Exercise (from the deck)

1. Set up Dio: base options, app version header, debug-only logging.
2. Generate DTOs: json_serializable with defaults and `unknownEnumValue`.
3. Add freezed: a sealed `AppError` union with value equality.
4. Write `guard` and `Result`: map `DioException` types to `AppError`.
5. Test with fixtures, including the warm-up's missing `note`.

**You're done when** the fixture sweep passes on a missing note, an unknown status and extra
fields, and a 409 becomes `alreadyShipped`.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `network/order_dto.dart` | `fieldRename: snake`, `unknownEnumValue`, nullable `note`; `toDomain()` returns null for unusable orders. |
| `network/result.dart` | A freezed `AppError` union and `guard()`: the only place that sees `DioException`. |
| `network/api_client.dart` | One configured `Dio`; a thin `OrdersApi`; null-aware map entry `'q': ?query`. |
| `data/network_orders_repository.dart` | Patterns on errors: `Err(error: HttpError(status: 409))`. |
| `test/network_test.dart` | Sweeps `mock-server/fixtures/orders.json`; `DioAdapter` for 409 and offline. |

## Check yourself

- Change `final String? note` to `final String note`. What does the fixture sweep say?
- Remove `unknownEnumValue`. Which order breaks?
