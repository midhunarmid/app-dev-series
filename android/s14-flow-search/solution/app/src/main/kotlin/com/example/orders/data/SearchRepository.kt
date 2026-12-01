package com.example.orders.data

import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import kotlinx.coroutines.delay

/** A one-shot search: a suspend function, not a Flow (session 14, "One value or many"). */
interface SearchRepository {
    suspend fun search(query: String): List<Order>
}

/**
 * Pretends to be a server. Shorter queries are slower, which is exactly how the
 * warm-up race happens: "ca" comes back after "cat" and overwrites it.
 */
class InMemorySearchRepository(private val all: List<Order> = sampleOrders) : SearchRepository {
    override suspend fun search(query: String): List<Order> {
        delay(if (query.length < 3) 1_500 else 300)
        return all.filter { it.title.contains(query, ignoreCase = true) }
    }
}
