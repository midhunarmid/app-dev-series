package com.example.ordersfire.flags

import com.example.ordersfire.BuildConfig
import com.google.firebase.remoteconfig.FirebaseRemoteConfig
import com.google.firebase.remoteconfig.configUpdates
import com.google.firebase.remoteconfig.remoteConfigSettings
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await

/** Safe defaults: correct on their own, even if the server is never reached. */
val FLAG_DEFAULTS: Map<String, Any> = mapOf(
    "new_checkout" to false,
    "orders_page_size" to 20L,
    "assistant_enabled" to false,
    "assistant_model" to "gemini-2.5-flash",
)

/** One typed interface for every flag (session 41). ViewModels never see Remote Config. */
interface FeatureFlags {
    val newCheckout: StateFlow<Boolean>
    val assistantEnabled: StateFlow<Boolean>
    val assistantModel: String
}

class RemoteConfigFlags(private val rc: FirebaseRemoteConfig, scope: CoroutineScope) : FeatureFlags {
    override val newCheckout = MutableStateFlow(FLAG_DEFAULTS["new_checkout"] as Boolean)
    override val assistantEnabled = MutableStateFlow(FLAG_DEFAULTS["assistant_enabled"] as Boolean)
    override val assistantModel: String get() = rc.getString("assistant_model")

    init {
        scope.launch {
            rc.setDefaultsAsync(FLAG_DEFAULTS).await()
            rc.setConfigSettingsAsync(remoteConfigSettings {
                // The default is 12 hours: half of the warm-up's delay.
                minimumFetchIntervalInSeconds = if (BuildConfig.DEBUG) 0 else 3600
            }).await()
            runCatching { rc.fetchAndActivate().await() } // offline? defaults still hold
            refresh()
        }
        // The kill switch: running apps hear about changes in seconds.
        rc.configUpdates
            .onEach { rc.activate().await(); refresh() }
            .catch { /* reported in session 40's ErrorReporter in a real app */ }
            .launchIn(scope)
    }

    private fun refresh() {
        newCheckout.value = rc.getBoolean("new_checkout")
        assistantEnabled.value = rc.getBoolean("assistant_enabled")
    }
}
