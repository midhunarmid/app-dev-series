package com.example.ordersfire.orders

import com.google.firebase.firestore.DocumentSnapshot
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.MetadataChanges
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.QuerySnapshot
import com.google.firebase.firestore.snapshots
import com.google.firebase.firestore.toObject
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import com.google.firebase.perf.trace
import kotlinx.coroutines.tasks.await

/** What the list shows, including what hasn't reached the server yet. */
data class OrdersView(val orders: List<Order>, val offline: Boolean = false)

/** The screens' view of orders: Flows of domain models, never Firestore. */
interface OrdersSource {
    fun watchMine(uid: String, status: OrderStatus? = null): Flow<OrdersView>
}

class OrdersRepository(private val db: FirebaseFirestore) : OrdersSource {
    private val orders get() = db.collection("orders")

    /** The same condition the rules check (session 36): rules aren't filters. */
    private fun mine(uid: String) = orders
        .whereEqualTo("ownerId", uid)
        .orderBy("createdAt", Query.Direction.DESCENDING)

    /** The first page, live, with sync state. A status filter needs a composite index. */
    override fun watchMine(uid: String, status: OrderStatus?): Flow<OrdersView> {
        var query: Query = orders.whereEqualTo("ownerId", uid)
        if (status != null) query = query.whereEqualTo("status", status.wire)
        return query.orderBy("createdAt", Query.Direction.DESCENDING)
            .limit(20)
            .snapshots(MetadataChanges.INCLUDE)
            .map { it.toView() }
    }

    fun watchOne(id: String): Flow<Order?> = orders.document(id)
        .snapshots(MetadataChanges.INCLUDE)
        .map { it.toObject<OrderDoc>()?.toDomain(syncing = it.metadata.hasPendingWrites()) }

    /** Older orders, read once, after a cursor (not an offset). */
    suspend fun page(uid: String, after: DocumentSnapshot? = null): Pair<List<Order>, DocumentSnapshot?> {
        var query = mine(uid)
        if (after != null) query = query.startAfter(after)
        // Session 40: a custom trace for what users actually wait for.
        val snap = trace("load_orders") {
            putAttribute("source", "firestore")
            query.limit(20).get().await().also { putMetric("count", it.size().toLong()) }
        }
        return snap.toObjects(OrderDoc::class.java).map { it.toDomain() } to snap.documents.lastOrNull()
    }

    /** Fire and forget: the listener already shows the change, marked as syncing. */
    fun updateNote(orderId: String, note: String) {
        orders.document(orderId).update(mapOf("note" to note, "updatedAt" to FieldValue.serverTimestamp()))
    }

    private fun QuerySnapshot.toView() = OrdersView(
        orders = documents.mapNotNull { d ->
            d.toObject<OrderDoc>()?.toDomain(syncing = d.metadata.hasPendingWrites())
        },
        offline = metadata.isFromCache,
    )
}