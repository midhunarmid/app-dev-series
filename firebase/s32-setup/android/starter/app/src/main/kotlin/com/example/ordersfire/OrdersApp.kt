package com.example.ordersfire

import android.app.Application

class OrdersApp : Application() {
    override fun onCreate() {
        super.onCreate()
        // TODO (session 32): in debug builds (BuildConfig.USE_EMULATORS), point Firestore at
        // the emulator before any other call: Firebase.firestore.useEmulator("10.0.2.2", 8080)
    }
}
