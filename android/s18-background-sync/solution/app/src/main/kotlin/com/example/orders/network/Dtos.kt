package com.example.orders.network

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

/**
 * One shared, forgiving Json instance (session 15, "Configuration").
 * - ignoreUnknownKeys: new server fields don't break old app versions
 * - coerceInputValues: unknown enum values fall back to the property's default
 * - explicitNulls = false: don't send "field": null for unset properties
 */
val AppJson = Json {
    ignoreUnknownKeys = true
    coerceInputValues = true
    explicitNulls = false
}

/** Every server enum gets an Unknown value, and properties default to it (session 15 warm-up). */
@Serializable
enum class OrderStatusDto {
    @SerialName("placed") Placed,
    @SerialName("shipped") Shipped,
    @SerialName("delivered") Delivered,
    @SerialName("cancelled") Cancelled,
    Unknown,
}

/** A DTO mirrors the JSON, not the domain. Defaults make missing fields safe. */
@Serializable
data class OrderDto(
    val id: String,
    @SerialName("order_number") val number: String,
    val title: String = "",
    val status: OrderStatusDto = OrderStatusDto.Unknown,
    @SerialName("total_minor") val totalMinor: Long,
    val currency: String,
    @SerialName("placed_at") val placedAt: String,
    val note: String? = null,
    @SerialName("tracking_url") val trackingUrl: String? = null,
    @SerialName("is_favourite") val isFavourite: Boolean = false,
    val items: List<OrderItemDto> = emptyList(),
)

@Serializable
data class OrderItemDto(val sku: String, val name: String = "", val qty: Int = 1)

@Serializable
data class PageDto<T>(
    val page: Int = 1,
    @SerialName("has_more") val hasMore: Boolean = false,
    val items: List<T> = emptyList(),
)

@Serializable
data class FavouriteDto(val favourite: Boolean)

@Serializable
data class ApiError(val code: String = "unknown", val message: String? = null)
