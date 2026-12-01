package com.example.orders.model

import java.text.NumberFormat
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Currency
import java.util.Locale

/** Money as minor units (paise, cents) plus a currency. Never a Double. */
data class Money(val minor: Long, val currency: Currency) {
    fun format(locale: Locale = Locale.getDefault()): String {
        val f = NumberFormat.getCurrencyInstance(locale)
        f.currency = currency
        return f.format(minor / 100.0)
    }

    companion object {
        fun inr(minor: Long) = Money(minor, Currency.getInstance("INR"))
    }
}

enum class OrderStatus { Placed, Shipped, Delivered, Cancelled, Processing }

data class Order(
    val id: String,
    val number: String,
    val title: String,
    val status: OrderStatus,
    val total: Money,
    val placedOn: LocalDate,
) {
    val placedLabel: String get() = placedOn.format(DateTimeFormatter.ofPattern("d MMM yyyy"))
}

/** Hard-coded data for session 11. Session 15 replaces this with the network. */
val sampleOrders: List<Order> = listOf(
    Order("1001", "A-1001", "Assam tea, 500 g", OrderStatus.Shipped, Money.inr(34900), LocalDate.of(2026, 11, 2)),
    Order("1002", "A-1002", "Ceramic mug", OrderStatus.Placed, Money.inr(49900), LocalDate.of(2026, 11, 5)),
    Order("1003", "A-1003", "Chai masala", OrderStatus.Processing, Money.inr(19900), LocalDate.of(2026, 11, 7)),
    Order(
        "1004", "A-1004",
        "Steel tumbler with a deliberately long product name to test truncation",
        OrderStatus.Delivered, Money.inr(59900), LocalDate.of(2026, 10, 28),
    ),
) + (5..2000).map { i ->
    Order(
        id = "${1000 + i}",
        number = "A-${1000 + i}",
        title = listOf("Darjeeling tea", "Tea strainer", "Cardamom pods", "Glass teapot", "Honey, 1 kg")[i % 5],
        status = OrderStatus.entries[i % 3],
        total = Money.inr(9_900L + (i * 3_700L) % 90_000L),
        placedOn = LocalDate.of(2026, 10, 1 + i % 28),
    )
}
