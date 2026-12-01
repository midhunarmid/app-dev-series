# Session 3 — Clean code and SOLID: refactor the signup screen

**Goal:** this is the "sample signup screen" from the deck's exercise. One widget does
everything: validation, networking, analytics, navigation and UI, with names like `c1`, `b` and `go`.
Refactor it in small, safe steps without changing behaviour.

## Run it

```bash
cd starter
flutter pub get
flutter test        # 3 behaviour tests: they must pass after EVERY step
```

## Exercise (from the deck)

1. **Names:** `c1` → `nameController`, `b` → `acceptedTerms`, `go` → `submit`. Run the tests.
2. **Extract pure rules** into a `SignupValidator` with unit tests. Run the tests.
3. **Move the logic out** of the widget: a `SignupController` that takes an `AccountsApi` and
   `Analytics` (interfaces) so tests can pass fakes. Run the tests.
4. **Split the build method** into small widget classes (fields, checkbox, error, button).
5. Repeat until each piece has one reason to change.

**You're done when** the behaviour tests still pass, the rules are unit-tested without widgets,
and no class does more than one job.

## Walkthrough of the solution

| File | What changed | SOLID |
|---|---|---|
| `signup_validator.dart` | Pure rules, no Flutter, unit-tested | S |
| `signup_controller.dart` | Logic behind `AccountsApi` and `Analytics` interfaces | S, D |
| `signup_screen.dart` | Renders state, forwards events; small widget classes | S, I |
| `test/signup_validator_test.dart` | Fast tests with fakes, no pumping | |
| `test/signup_screen_test.dart` | Unchanged from the starter: proof behaviour didn't change | |

## Check yourself

- Which step would you skip if you only had ten minutes, and why is "names" never that step?
- Where would a "password strength meter" go now? How many files would it touch?
