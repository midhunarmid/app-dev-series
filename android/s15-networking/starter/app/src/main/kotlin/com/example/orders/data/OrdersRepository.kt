package com.example.orders.data

import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.update

interface OrdersRepository {
    fun orders(): Flow<List<Order>>
    fun order(id: String): Flow<Order?>
    fun favourites(): Flow<Set<String>>
    suspend fun toggleFavourite(id: String)
}

class InMemoryOrdersRepository(
    private val all: List<Order> = sampleOrders,
) : OrdersRepository {
    private val favs = MutableStateFlow<Set<String>>(emptySet())

    override fun orders(): Flow<List<Order>> = flowOf(all)
    override fun order(id: String): Flow<Order?> = flowOf(all.firstOrNull { it.id == id })
    override fun favourites(): StateFlow<Set<String>> = favs.asStateFlow()
    override suspend fun toggleFavourite(id: String) =
        favs.update { if (id in it) it - id else it + id }
}

/**
 * A tiny hand-written container (session 5): one repository shared by every screen,
 * so the list and the detail agree. Session 17 replaces this with Hilt.
 */
object AppGraph {
    val ordersRepository: OrdersRepository by lazy { InMemoryOrdersRepository() }
    val searchRepository: SearchRepository by lazy { InMemorySearchRepository() }
}
