package com.example.ordersfire.orders

import com.google.firebase.Timestamp
import com.google.firebase.firestore.DocumentId
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.ServerTimestamp

/**
 * The Firestore DTO (session 34). Every property has a default, because the SDK
 * needs a no-argument constructor. Map it to [Order] at the edge.
 */
data class OrderDoc(
    @DocumentId val id: String = "",
    val ownerId: String = "",
    val number: String = "",
    val status: String? = null,
    val items: List<ItemDoc> = emptyList(),
    val itemCount: Long = 0,
    val totalMinor: Long = 0,
    val currency: String = "EUR",
    val note: String? = null,
    val eta: String? = null,
    @ServerTimestamp val createdAt: Timestamp? = null,
    val photoPaths: List<String> = emptyList(),
)

data class ItemDoc(
    val productId: String = "",
    val name: String = "",
    val qty: Long = 0,
    val priceMinor: Long = 0,
)

/** Tolerant: unknown statuses and missing fields never crash an old app. */
fun OrderDoc.toDomain(syncing: Boolean = false) = Order(
    id = id,
    ownerId = ownerId,
    number = number.ifEmpty { "?" },
    status = OrderStatus.fromWire(status),
    items = items.map { OrderItem(it.productId, it.name, it.qty.toInt(), it.priceMinor) },
    totalMinor = totalMinor,
    currency = currency,
    note = note,
    eta = eta,
    createdAt = createdAt?.toDate(),
    photoPaths = photoPaths,
    syncing = syncing,
)

/** The fields the security rules allow on create (keep in sync with validNewOrder). */
val CREATE_FIELDS = setOf(
    "ownerId", "number", "status", "items", "itemCount", "totalMinor", "currency", "createdAt",
)

/** A new order, exactly as the rules expect it: server time, owner, status placed. */
fun Order.toCreateMap(): Map<String, Any> = mapOf(
    "ownerId" to ownerId,
    "number" to number,
    "status" to OrderStatus.PLACED.wire,
    "items" to items.map {
        mapOf("productId" to it.productId, "name" to it.name, "qty" to it.qty, "priceMinor" to it.priceMinor)
    },
    "itemCount" to items.size,
    "totalMinor" to items.sumOf { it.lineMinor },
    "currency" to currency,
    "createdAt" to FieldValue.serverTimestamp(),
)