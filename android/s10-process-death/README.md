# Session 10 — Anatomy of an Android app: process death

**Goal:** reproduce the warm-up bug ("my checkout form was empty when I came back") on demand,
then fix it.

## Run it

Open `starter/` in Android Studio and run it. Fill in every field and tap the button a few times.
Then try each of these, and write down what survives:

1. Rotate the phone.
2. Toggle dark mode from Quick Settings.
3. Press **Home**, run the command below, then reopen the app **from Recents**:

```bash
adb shell am kill com.example.checkout
```

## Exercise (from the deck)

1. Build a small form (done for you in `starter/`).
2. Rotate and toggle dark mode. Note what survives.
3. Kill the process. Note what survives.
4. Explain each result using the "what survives" table from the deck.
5. Fix it: move the right pieces to `SavedStateHandle` or `rememberSaveable`.

**You're done when** the address and promo code survive rotation, dark mode, and
`adb shell am kill`, without saving anything large.

## What the solution changes

| Field | Starter | Solution | Survives process death? |
|---|---|---|---|
| Address | `MutableStateFlow` in the ViewModel | `saved.getStateFlow("address", "")` | Yes |
| Promo code | `remember { }` | `rememberSaveable { }` | Yes |
| Gift note | ViewModel field | unchanged, on purpose | No (rotation only) |
| Tap counter | `remember { }` | unchanged, on purpose | No |

```kotlin
class CheckoutViewModel(private val saved: SavedStateHandle) : ViewModel() {
    val address = saved.getStateFlow("address", "")
    fun onAddressChanged(text: String) { saved["address"] = text }
}
```

## Check yourself

- Why does reopening from the **launcher icon** sometimes start fresh, while Recents restores state?
- What would happen if you saved a 2 MB list in `SavedStateHandle`?
