package com.example.orders.data

import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import com.example.orders.network.OrdersApi
import com.example.orders.network.toDomain
import kotlinx.coroutines.delay
import javax.inject.Inject

/** A one-shot search: a suspend function, not a Flow (session 14). Throws on failure. */
interface SearchRepository {
    suspend fun search(query: String): List<Order>
}

/** Session 15: the server does the searching. Errors surface as SearchUi.Error via catch. */
class NetworkSearchRepository @Inject constructor(private val api: OrdersApi) : SearchRepository {
    override suspend fun search(query: String): List<Order> =
        api.orders(page = 1, query = query).items.mapNotNull { it.toDomain() }
}

class InMemorySearchRepository(private val all: List<Order> = sampleOrders) : SearchRepository {
    override suspend fun search(query: String): List<Order> {
        delay(if (query.length < 3) 1_500 else 300)
        return all.filter { it.title.contains(query, ignoreCase = true) }
    }
}
