package com.example.orders.network

import com.example.orders.model.Money
import com.example.orders.model.Order
import com.example.orders.model.OrderStatus
import java.time.Instant
import java.time.ZoneOffset
import java.util.Currency

/**
 * DTOs stop here. Returns null for orders the app can't use, so the repository
 * filters them out instead of crashing a screen (session 15, "Mapping").
 */
fun OrderDto.toDomain(): Order? {
    val currency = runCatching { Currency.getInstance(currency) }.getOrNull() ?: return null
    val placed = runCatching { Instant.parse(placedAt).atZone(ZoneOffset.UTC).toLocalDate() }.getOrNull()
        ?: return null
    return Order(
        id = id,
        number = number,
        title = title.ifBlank { items.firstOrNull()?.name ?: number },
        status = when (status) {
            OrderStatusDto.Placed -> OrderStatus.Placed
            OrderStatusDto.Shipped -> OrderStatus.Shipped
            OrderStatusDto.Delivered -> OrderStatus.Delivered
            OrderStatusDto.Cancelled -> OrderStatus.Cancelled
            OrderStatusDto.Unknown -> OrderStatus.Processing // "on_hold" lands here
        },
        total = Money(totalMinor, currency),
        placedOn = placed,
    )
}
