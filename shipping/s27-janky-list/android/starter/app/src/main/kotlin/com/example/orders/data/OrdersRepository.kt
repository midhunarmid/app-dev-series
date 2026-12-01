package com.example.orders.data

import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.update

/**
 * Where orders and favourites come from. Session 12 keeps it in memory;
 * session 15 swaps in the network, session 16 a database. The ViewModel never changes.
 */
interface OrdersRepository {
    fun orders(): Flow<List<Order>>
    fun favourites(): Flow<Set<String>>
    suspend fun toggleFavourite(id: String)
}

class InMemoryOrdersRepository(
    private val all: List<Order> = sampleOrders,
) : OrdersRepository {
    private val favs = MutableStateFlow<Set<String>>(emptySet())

    override fun orders(): Flow<List<Order>> = flowOf(all)
    override fun favourites(): StateFlow<Set<String>> = favs.asStateFlow()

    // Favourites are tracked by ID, not by row position: the fix for the
    // "heart moved rows" bug in the session 12 warm-up.
    override suspend fun toggleFavourite(id: String) =
        favs.update { if (id in it) it - id else it + id }
}
