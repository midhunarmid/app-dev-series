package com.example.orders.navigation

import kotlinx.serialization.Serializable

/** Routes are types; arguments are properties (session 13, "Routes"). */
@Serializable data object Orders

@Serializable data class OrderDetail(val orderId: String)

@Serializable data object Search

/** One deep-link base, used by the manifest intent filter and the NavHost. */
const val DEEP_LINK_BASE = "https://shop.example.com/order"
