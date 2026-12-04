package com.example.ordersfire.cart

import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.SetOptions
import com.google.firebase.firestore.snapshots
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.tasks.await

/** The guest's cart lives under their uid: users/{uid}/cart/{productId}. */
interface CartStore {
    suspend fun load(uid: String): Map<String, Long>
    suspend fun mergeInto(uid: String, items: Map<String, Long>)
}

class FirestoreCartStore(private val db: FirebaseFirestore) : CartStore {
    private fun cart(uid: String) = db.collection("users").document(uid).collection("cart")

    override suspend fun load(uid: String): Map<String, Long> =
        cart(uid).get().await().documents.associate { it.id to (it.getLong("qty") ?: 0) }

    override suspend fun mergeInto(uid: String, items: Map<String, Long>) {
        val batch = db.batch()
        items.forEach { (productId, qty) ->
            batch.set(cart(uid).document(productId),
                mapOf("qty" to FieldValue.increment(qty)), SetOptions.merge())
        }
        batch.commit().await()
    }

    suspend fun add(uid: String, productId: String, qty: Long) {
        cart(uid).document(productId)
            .set(mapOf("qty" to FieldValue.increment(qty)), SetOptions.merge()).await()
    }

    fun count(uid: String): Flow<Long> = cart(uid).snapshots()
        .map { snap -> snap.documents.sumOf { it.getLong("qty") ?: 0 } }
}