# Session 17 — Dependency injection with Hilt

**Goal:** replace the hand-written `AppGraph` container with Hilt, without changing how any class
is tested. `starter/` is session 16's solution.

## Exercise (from the deck)

1. Set up Hilt: plugin, KSP, `@HiltAndroidApp`, `@AndroidEntryPoint`.
2. Constructor injection: `@Inject` on repositories.
3. Modules: provide Retrofit and Room; `@Binds` the repository interfaces.
4. Inject the ViewModels: `@HiltViewModel` and `hiltViewModel()`.
5. Swap it in a test: `@TestInstallIn` with a fake repository (instrumented test, stretch goal).

**You're done when** the app runs on Hilt and every existing unit test still passes untouched.

## Walkthrough of the solution

| File | What to look at |
|---|---|
| `di/AppModule.kt` | `@Provides @Singleton` for the API and database; `@Binds` for interfaces; an `@IsOnline` qualifier. |
| `OrdersApp.kt` | `@HiltAndroidApp`: the root of the graph. |
| `ui/*/…ViewModel.kt` | `@HiltViewModel class … @Inject constructor(...)`; `SavedStateHandle` arrives for free. |
| `ui/*/…Screen.kt` | Routes call `hiltViewModel()` instead of building factories by hand. |

What disappeared: the whole `AppGraph` object. What didn't change: every test in `src/test`,
because they call constructors directly. That's the point of constructor injection.

## Check yourself

- Remove `@Singleton` from `database()`. What goes wrong, and when?
- Inject an `Activity` context into a `@Singleton`. Why does Hilt's `@ApplicationContext` exist?
