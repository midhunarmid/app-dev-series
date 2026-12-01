package com.example.orders.data

import com.example.orders.db.OrderDao
import com.example.orders.db.OutboxEntity
import com.example.orders.db.toDomain
import com.example.orders.db.toEntity
import com.example.orders.model.Order
import com.example.orders.network.NetResult
import com.example.orders.network.OrdersApi
import com.example.orders.network.safeCall
import com.example.orders.network.safeResponse
import com.example.orders.network.toDomain
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import javax.inject.Inject

/**
 * Session 16: the database is the single source of truth.
 *  - Screens read ONLY from Room, so the app opens instantly and works offline.
 *  - The network's only job is to write fresh data INTO Room.
 */
/** Asks for the outbox to be synced. WorkManager in the app, a no-op in tests. */
fun interface SyncRequester {
    fun requestSync()
}

class OfflineFirstOrdersRepository @Inject constructor(
    private val dao: OrderDao,
    private val api: OrdersApi,
    private val sync: SyncRequester = SyncRequester {},
) : OrdersRepository {

    fun pendingChanges(): Flow<Int> = dao.observeOutboxCount()

    override fun orders(): Flow<List<Order>> =
        dao.observeAll().map { rows -> rows.map { it.toDomain() } }

    override fun order(id: String): Flow<Order?> = dao.observe(id).map { it?.toDomain() }

    override fun favourites(): Flow<Set<String>> = dao.observeFavouriteIds().map { it.toSet() }

    override suspend fun refresh(): RefreshResult = when (val r = safeCall { api.orders(page = 1) }) {
        is NetResult.Ok -> {
            val rows = r.value.items.mapNotNull { dto -> dto.toDomain()?.toEntity(dto.isFavourite) }
            dao.replaceAll(rows) // one transaction: no empty flash
            RefreshResult.Done
        }
        NetResult.Offline -> RefreshResult.Offline
        else -> RefreshResult.Failed
    }

    /**
     * Session 18: write locally, queue in the outbox, and let WorkManager deliver it.
     * Works offline, and survives the app being closed or the phone restarting.
     */
    override suspend fun toggleFavourite(id: String) {
        val nowFavourite = dao.isFavourite(id) != true
        dao.favouriteWithOutbox(
            id, nowFavourite,
            OutboxEntity(type = "favourite", orderId = id, favourite = nowFavourite, createdAt = System.currentTimeMillis()),
        )
        sync.requestSync()
    }

    override suspend fun cancel(id: String): CancelOutcome = when (val r = safeResponse { api.cancel(id) }) {
        is NetResult.Ok -> CancelOutcome.Cancelled.also { dao.setStatus(id, "Cancelled") }
        NetResult.Offline -> CancelOutcome.TryAgainOnline
        is NetResult.Http -> if (r.code == 409) CancelOutcome.AlreadyShipped else CancelOutcome.Failed
        is NetResult.Unexpected -> CancelOutcome.Failed
    }
}
