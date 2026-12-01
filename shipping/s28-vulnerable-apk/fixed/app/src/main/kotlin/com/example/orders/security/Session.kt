package com.example.orders.security

import android.util.Log
import com.example.orders.BuildConfig

/** Where the app keeps the signed-in user's token. */
class Session(private val store: TokenStore) {

    fun save(token: String) {
        // FIX 2: never log secrets. If you must log, log that it happened, and only in debug.
        if (BuildConfig.DEBUG) Log.d("Session", "token saved (${token.length} chars)")
        store.write(token)
    }

    val token: String? get() = store.read()
}

/**
 * FIX 6: put the token behind an interface. In the app, back it with Keystore-encrypted
 * storage (for example DataStore plus a Tink AEAD key held in the Android Keystore).
 */
interface TokenStore {
    fun write(token: String)
    fun read(): String?
}

class InMemoryTokenStore : TokenStore {
    private var value: String? = null
    override fun write(token: String) { value = token }
    override fun read(): String? = value
}

/**
 * FIX 7: the server decides. The app asks "what may this user do?" and only uses the
 * answer to show or hide UI. Every premium API call is checked again on the server.
 */
interface EntitlementsApi {
    suspend fun entitlements(token: String): Set<String>
}

class PremiumGate(private val api: EntitlementsApi, private val session: Session) {
    suspend fun canExport(): Boolean {
        val token = session.token ?: return false
        return "export" in api.entitlements(token)
    }
}