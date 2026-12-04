package com.example.ordersfire.hello

import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow

/**
 * Starter: an in-memory list. Session 32's exercise moves it to Firestore:
 *   db.collection("hello").document().set(mapOf("message" to ..., "at" to serverTimestamp()))
 *   latest() = orderBy("at", DESCENDING).limit(5).snapshots()
 */
class HelloRepository {
    private val messages = MutableStateFlow<List<String>>(emptyList())

    suspend fun sayHello(message: String) {
        val error = HelloRules.validate(message)
        require(error == null) { error.orEmpty() }
        messages.value = (listOf(message.trim()) + messages.value).take(5) // TODO: Firestore
    }

    fun latest(): Flow<List<String>> = messages // TODO: a live Firestore query
}

/** The same limits the security rules enforce, checked early for a friendly message. */
object HelloRules {
    const val MAX_LENGTH = 100

    fun validate(message: String): String? = when {
        message.isBlank() -> "Say something first."
        message.trim().length > MAX_LENGTH -> "Keep it under $MAX_LENGTH characters."
        else -> null
    }
}
