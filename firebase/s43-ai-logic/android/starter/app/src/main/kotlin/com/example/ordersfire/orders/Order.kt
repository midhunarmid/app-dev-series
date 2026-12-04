package com.example.ordersfire.orders

import java.util.Date

/** The orders app's domain model (session 34). Screens use these, never DocumentSnapshots. */
enum class OrderStatus(val wire: String) {
    PLACED("placed"), ON_HOLD("on_hold"), SHIPPED("shipped"),
    DELIVERED("delivered"), CANCELLED("cancelled"),
    UNKNOWN("unknown"); // a status this app version doesn't know yet

    companion object {
        fun fromWire(value: String?): OrderStatus =
            entries.firstOrNull { it.wire == value && it != UNKNOWN } ?: UNKNOWN
    }
}

data class OrderItem(
    val productId: String,
    val name: String,      // a snapshot: the name when ordered
    val qty: Int,
    val priceMinor: Long,  // a snapshot: the price when ordered, in cents
) {
    val lineMinor: Long get() = qty * priceMinor
}

data class Order(
    val id: String,
    val ownerId: String,
    val number: String,     // what customers see; not the document ID
    val status: OrderStatus,
    val items: List<OrderItem>,
    val totalMinor: Long,
    val currency: String,
    val note: String? = null,
    val eta: String? = null,  // only when the carrier gave one
    val createdAt: Date? = null,
    val photoPaths: List<String> = emptyList(),
    val syncing: Boolean = false,
) {
    val firstItemName: String get() = items.firstOrNull()?.name.orEmpty()
}

fun formatMoney(minor: Long, currency: String): String {
    val symbol = when (currency) { "EUR" -> "€"; "GBP" -> "£"; "USD" -> "$"; else -> "" }
    return symbol + "%.2f".format(java.util.Locale.ROOT, minor / 100.0)
}