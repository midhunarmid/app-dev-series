# Session 14 — Coroutines and Flow in depth: the search pipeline

**Goal:** fix the warm-up's "search box that lies": typing "cat" fires three requests and the
slow "ca" result overwrites "cat". `starter/` is session 13's solution.

## Exercise (from the deck)

1. Fake a slow search: shorter queries take longer (see `InMemorySearchRepository`).
2. Write the pipeline: `debounce`, `distinctUntilChanged`, `flatMapLatest`, `catch`.
3. Add `Loading`, `Results` and `Error` states in a sealed interface.
4. Test it with `runTest` and virtual time.
5. Break it on purpose: swap `flatMapLatest` for `flatMapMerge` and watch the test fail.

**You're done when** a test proves that typing quickly sends one search, and a slow older
search can't overwrite a newer one.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `ui/search/SearchViewModel.kt` | The whole pipeline in one expression, ending in `stateIn(WhileSubscribed(5_000))`. |
| `data/SearchRepository.kt` | A one-shot `suspend fun`, not a Flow. The fake makes short queries slower. |
| `test/.../SearchViewModelTest.kt` | `StandardTestDispatcher(testScheduler)` as Main; `advanceTimeBy(400)` lets "te" start; typing "tea" cancels it. |

```kotlin
val results = query
    .debounce(300)
    .map { it.trim() }
    .distinctUntilChanged()
    .flatMapLatest { q ->
        if (q.length < 2) flowOf(SearchUi.Idle)
        else flow { emit(SearchUi.Loading); emit(SearchUi.Results(repo.search(q))) }
            .catch { emit(SearchUi.Error) }
    }
    .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), SearchUi.Idle)
```

## Check yourself

- Replace `flatMapLatest` with `flatMapMerge`. Which test fails, and what does it show?
- Remove `debounce`. How many searches does `typingFastSearchesOnce` record now?
- Why does the test call `Dispatchers.setMain` with a dispatcher sharing `testScheduler`?
