package com.example.ordersfire

import android.app.Application
import com.example.ordersfire.push.OrderNotifier
import com.google.firebase.Firebase
import com.google.firebase.auth.auth
import com.google.firebase.crashlytics.crashlytics
import com.google.firebase.firestore.firestore
import com.google.firebase.storage.storage
import com.google.firebase.functions.functions

class OrdersApp : Application() {
    override fun onCreate() {
        super.onCreate()
        // FirebaseApp has already started itself from google-services.json.
        installAppCheck() // session 42: before any other Firebase call
        if (BuildConfig.USE_EMULATORS) useEmulators()
        OrderNotifier(this).createChannels() // session 39: before any message arrives
        // Session 40: your own crashes while coding aren't data.
        Firebase.crashlytics.isCrashlyticsCollectionEnabled = !BuildConfig.DEBUG
        Firebase.crashlytics.setCustomKey("env", if (BuildConfig.USE_EMULATORS) "dev" else "prod")
    }

    /** Session 32: must run before any other call to each product. */
    private fun useEmulators() {
        val host = "10.0.2.2" // the laptop, seen from the Android emulator
        Firebase.auth.useEmulator(host, 9099)
        Firebase.firestore.useEmulator(host, 8080)
        Firebase.storage.useEmulator(host, 9199)
        Firebase.functions(REGION).useEmulator(host, 5001)
    }
}

/** Same region as the functions, or every call is not-found. */
const val REGION = "europe-west1"
