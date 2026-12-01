# Session 28 — Security: attack an app, then fix it

> **Teaching material.** `vulnerable/` is deliberately insecure. The "API key" in it is fake.
> Never copy these patterns into a real app.

| Folder | What it is |
|---|---|
| `vulnerable/` | The sample APK from the deck's exercise: seven planted flaws |
| `fixed/` | The same app with each flaw fixed, and a test for the server-side premium check |

## Build the APK

```bash
cd vulnerable
./gradlew assembleDebug
# APK: app/build/outputs/apk/debug/app-debug.apk
```

## Exercise (from the deck)

1. **Decompile.** Open the APK in [jadx](https://github.com/skylot/jadx) (`jadx-gui app-debug.apk`).
2. **Find secrets.** Text search (Ctrl+Shift+F) for `key`, `token`, `http://`, `sk_`.
3. **Check the manifest.** Resources → `AndroidManifest.xml`: exported components, `allowBackup`,
   `debuggable`, cleartext traffic. Try opening an exported screen yourself:
   `adb shell am start -n com.example.orders/.AdminActivity`
4. **Look for trust bugs.** Where does the app decide something the server should decide?
5. **Write the fixes.** For each: app, server, or both?

**You're done when** you've found at least three issues and can say how and where each is fixed.

## The seven flaws (spoilers)

| # | Flaw | Where | Fix (in `fixed/`) | App or server? |
|---|---|---|---|---|
| 1 | Hard-coded API key | `security/ApiConfig.kt` | No secrets in the APK; your server calls the third party | Server |
| 2 | Token written to logcat | `security/Session.kt` | Never log secrets; debug-only, redacted logs | App |
| 3 | Exported admin screen, no permission | Manifest, `AdminActivity.kt` | Removed; internal screens are `exported="false"` | App |
| 4 | `allowBackup="true"` | Manifest | `allowBackup="false"` plus `data_extraction_rules.xml` | App |
| 5 | Cleartext HTTP for every host | Manifest, `ApiConfig.kt` | HTTPS only via `network_security_config.xml` | App |
| 6 | Token in plain SharedPreferences | `security/Session.kt` | `TokenStore` interface, backed by Keystore-encrypted storage | App |
| 7 | Premium decided on the device | `Session.isPremium` | `PremiumGate` asks the server; the server checks every premium call | Both |

Also notice: the debug APK is `debuggable`. The release build in `fixed/` turns on R8
(`isMinifyEnabled = true`). Obfuscation slows a reader down; it hides nothing.

## Check yourself

- Flaw 1: if the key must be in the app (a maps SDK key, say), what limits its damage?
- Flaw 7: the fixed app still hides the Export button for free users. Why is that fine?