package com.example.ordersfire.push

import java.net.URI

/**
 * Turns a link from a push message into an order ID, or null.
 * A push payload is data, and data can be wrong: only our domain, only known paths.
 */
fun orderIdFromLink(link: String?): String? {
    val uri = runCatching { URI(link ?: return null) }.getOrNull() ?: return null
    if (uri.scheme != "https" || uri.host != "shop.example.com") return null
    val parts = uri.path.orEmpty().trim('/').split('/')
    return if (parts.size == 2 && parts[0] == "orders" && parts[1].isNotEmpty()) parts[1] else null
}
