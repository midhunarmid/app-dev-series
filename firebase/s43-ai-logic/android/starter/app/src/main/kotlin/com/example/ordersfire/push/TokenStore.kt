package com.example.ordersfire.push

import com.google.firebase.Firebase
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.messaging.messaging
import kotlinx.coroutines.tasks.await

/** Push tokens live under the user: users/{uid}/tokens/{token} (session 39). */
class TokenStore(private val db: FirebaseFirestore) {
    private fun doc(uid: String, token: String) =
        db.collection("users").document(uid).collection("tokens").document(token)

    /** The token is the document ID, so saving twice is the same write. */
    suspend fun save(uid: String, token: String) {
        doc(uid, token).set(mapOf("platform" to "android", "updatedAt" to FieldValue.serverTimestamp())).await()
    }

    suspend fun registerDevice(uid: String) = save(uid, Firebase.messaging.token.await())

    /** Sign-out: this phone stops getting their notifications. */
    suspend fun unregister(uid: String) {
        val token = Firebase.messaging.token.await()
        doc(uid, token).delete().await()
        Firebase.messaging.deleteToken().await()
    }
}
