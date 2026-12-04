package com.example.ordersfire.hello

import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.snapshots
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.tasks.await

/** Session 32's first write: one small document, visible in the Emulator UI. */
class HelloRepository(private val db: FirebaseFirestore) {

    suspend fun sayHello(message: String) {
        val error = HelloRules.validate(message)
        require(error == null) { error.orEmpty() }
        db.collection("hello").document()
            .set(mapOf("message" to message.trim(), "at" to FieldValue.serverTimestamp()))
            .await()
    }

    fun latest(): Flow<List<String>> = db.collection("hello")
        .orderBy("at", Query.Direction.DESCENDING)
        .limit(5)
        .snapshots()
        .map { snap -> snap.documents.mapNotNull { it.getString("message") } }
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