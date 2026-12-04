package com.example.ordersfire.telemetry

import android.os.Bundle
import com.google.firebase.Firebase
import com.google.firebase.analytics.analytics

/** The event catalogue (session 41): every event the app sends, typed, in one place. */
sealed class AnalyticsEvent(val name: String) {
    abstract val params: Map<String, Any>

    /** Google's recommended purchase event: revenue reports understand it. */
    data class OrderPlaced(val items: Int, val valueMinor: Long, val currency: String) :
        AnalyticsEvent("purchase") {
        override val params = mapOf("item_count" to items, "value" to valueMinor / 100.0, "currency" to currency)
    }

    data class OrderCancelled(val status: String) : AnalyticsEvent("order_cancelled") {
        override val params = mapOf("order_status" to status)
    }

    data object ShippingAlertsEnabled : AnalyticsEvent("shipping_alerts_enabled") {
        override val params = emptyMap<String, Any>()
    }
}

interface Analytics { fun log(event: AnalyticsEvent) }

class FirebaseAnalyticsTracker : Analytics {
    override fun log(event: AnalyticsEvent) = Firebase.analytics.logEvent(event.name, event.toBundle())
}

fun AnalyticsEvent.toBundle() = Bundle().apply {
    params.forEach { (k, v) ->
        when (v) {
            is Int -> putLong(k, v.toLong())
            is Long -> putLong(k, v)
            is Double -> putDouble(k, v)
            else -> putString(k, v.toString())
        }
    }
}
