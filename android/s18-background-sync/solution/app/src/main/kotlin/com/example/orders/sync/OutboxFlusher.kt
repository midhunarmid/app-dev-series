package com.example.orders.sync

import com.example.orders.db.OrderDao
import com.example.orders.network.FavouriteDto
import com.example.orders.network.NetResult
import com.example.orders.network.OrdersApi
import com.example.orders.network.safeResponse
import javax.inject.Inject

sealed interface FlushResult {
    data object Done : FlushResult
    /** Temporary problem (offline, 5xx): ask WorkManager to retry with backoff. */
    data object Retry : FlushResult
    /** Entries the server will never accept. Removed from the queue so they don't block it. */
    data class Rejected(val orderIds: List<String>) : FlushResult
}

/**
 * The real work, in a plain class, so it's unit-testable without WorkManager.
 * The worker is just glue (session 18, "A worker").
 */
class OutboxFlusher @Inject constructor(
    private val dao: OrderDao,
    private val api: OrdersApi,
) {
    suspend fun flush(maxAttempts: Int = 5): FlushResult {
        val rejected = mutableListOf<String>()
        for (entry in dao.outbox()) { // oldest first
            val r = safeResponse {
                api.setFavourite(entry.orderId, FavouriteDto(entry.favourite), idempotencyKey = entry.id)
            }
            when {
                r is NetResult.Ok -> {
                    dao.deleteOutbox(entry.id)
                    dao.setPending(entry.orderId, false)
                }
                r is NetResult.Http && r.code in 400..499 && r.code != 408 && r.code != 429 -> {
                    // Poison entry: the server will never accept it. Revert and move on.
                    dao.deleteOutbox(entry.id)
                    dao.setFavourite(entry.orderId, !entry.favourite)
                    dao.setPending(entry.orderId, false)
                    rejected += entry.orderId
                }
                entry.attempts + 1 >= maxAttempts -> {
                    dao.deleteOutbox(entry.id)
                    dao.setPending(entry.orderId, false)
                    rejected += entry.orderId
                }
                else -> {
                    dao.bumpAttempts(entry.id)
                    return FlushResult.Retry // keep order: stop at the first temporary failure
                }
            }
        }
        return if (rejected.isEmpty()) FlushResult.Done else FlushResult.Rejected(rejected)
    }
}
