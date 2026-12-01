# Session 7 — Async programming demystified: spot the bug

**Goal:** five short async snippets that compile and "mostly work". Each has a test that exposes
the bug. Name it, explain what users would see, and fix it.

## Run it

```bash
cd starter
./gradlew test        # Windows: .\gradlew.bat test   (all five fail)
```

Plain Kotlin on the JVM: no Android needed. Open the folder in IntelliJ IDEA or Android Studio.

## The five bugs

| # | Snippet | Symptom |
|---|---|---|
| 1 | `async { }.await()` twice in a row | The dashboard takes twice as long: the calls run one after another. |
| 2 | `GlobalScope.launch` | Leaving the screen doesn't stop the work. Leaks and wasted battery. |
| 3 | `runCatching { }` around a suspend call | Closing the screen is reported as an error, and the coroutine carries on. |
| 4 | `total++` from 100 parallel coroutines | The count is sometimes wrong: a data race. |
| 5 | Two `collect` calls in one coroutine | The second flow never updates anything: `collect` on a hot flow never returns. |

**You're done when** `./gradlew test` passes, and you can explain each fix in one sentence.

## The fixes (in `solution/`)

1. Start both with `async`, then `await` both.
2. Launch in the scope whose lifetime matches the work.
3. Catch `CancellationException` and rethrow it; handle real exceptions separately.
4. Use an `AtomicInteger` (or a `Mutex`, or sum per-worker results).
5. One `launch` per `collect`.

The same mental model covers Dart: `Future.wait`, `mounted` checks, and cancelling stream
subscriptions are the Flutter versions of fixes 1, 2 and 5.
