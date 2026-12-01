package com.example.orders.security

import android.content.Context
import android.util.Log

/** Where the app keeps the signed-in user's token. */
class Session(context: Context) {
    // FLAW 6: plain SharedPreferences, readable from a backup or a rooted device.
    private val prefs = context.getSharedPreferences("session", Context.MODE_PRIVATE)

    fun save(token: String, isPremium: Boolean) {
        // FLAW 2: the token goes to logcat, where bug reports and other tools can read it.
        Log.d("Session", "saved token=$token premium=$isPremium")
        prefs.edit().putString("token", token).putBoolean("premium", isPremium).apply()
    }

    val token: String? get() = prefs.getString("token", null)

    // FLAW 7: the premium decision is made on the device. Flip one boolean
    // (or patch this method) and paid features unlock.
    val isPremium: Boolean get() = prefs.getBoolean("premium", false)
}