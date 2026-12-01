package com.example.orders.security

/**
 * FLAW 1: a secret in source. Strings like this survive R8 and show up in jadx in seconds.
 * (The key is fake. Never put a real one in a teaching repo, or any repo.)
 */
object ApiConfig {
    const val BASE_URL = "http://api.example.com/v1/"
    const val API_KEY = "sk_live_FAKE_51Hx9demoKEYdoNotUse0000"
}