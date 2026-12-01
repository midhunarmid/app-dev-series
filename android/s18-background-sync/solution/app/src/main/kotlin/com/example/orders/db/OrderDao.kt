package com.example.orders.db

import androidx.room.Dao
import androidx.room.Query
import androidx.room.Transaction
import androidx.room.Upsert
import kotlinx.coroutines.flow.Flow

/**
 * Flow queries emit again whenever the table changes: that's what makes the
 * database the single source of truth for every screen (session 16).
 */
@Dao
abstract class OrderDao {
    @Query("SELECT * FROM orders ORDER BY placedOnEpochDay DESC")
    abstract fun observeAll(): Flow<List<OrderEntity>>

    @Query("SELECT * FROM orders WHERE id = :id")
    abstract fun observe(id: String): Flow<OrderEntity?>

    @Query("SELECT id FROM orders WHERE isFavourite = 1")
    abstract fun observeFavouriteIds(): Flow<List<String>>

    @Upsert
    abstract suspend fun upsertAll(orders: List<OrderEntity>)

    @Query("DELETE FROM orders WHERE pending = 0")
    abstract suspend fun clearSynced()

    @Query("SELECT isFavourite FROM orders WHERE id = :id")
    abstract suspend fun isFavourite(id: String): Boolean?

    @Query("UPDATE orders SET isFavourite = :favourite WHERE id = :id")
    abstract suspend fun setFavourite(id: String, favourite: Boolean)

    @Query("UPDATE orders SET status = :status WHERE id = :id")
    abstract suspend fun setStatus(id: String, status: String)

    @Query("SELECT id FROM orders WHERE pending = 1")
    abstract suspend fun pendingIds(): List<String>

    // --- Outbox (session 18) ---

    @androidx.room.Insert
    abstract suspend fun insertOutbox(entry: OutboxEntity)

    /** Oldest first: changes must reach the server in the order the user made them. */
    @Query("SELECT * FROM outbox ORDER BY createdAt ASC")
    abstract suspend fun outbox(): List<OutboxEntity>

    @Query("SELECT COUNT(*) FROM outbox")
    abstract fun observeOutboxCount(): Flow<Int>

    @Query("DELETE FROM outbox WHERE id = :id")
    abstract suspend fun deleteOutbox(id: String)

    @Query("UPDATE outbox SET attempts = attempts + 1 WHERE id = :id")
    abstract suspend fun bumpAttempts(id: String)

    @Query("UPDATE orders SET pending = :pending WHERE id = :id")
    abstract suspend fun setPending(id: String, pending: Boolean)

    /** The local change and its outbox entry are saved together, or not at all. */
    @Transaction
    open suspend fun favouriteWithOutbox(id: String, favourite: Boolean, entry: OutboxEntity) {
        setFavourite(id, favourite)
        setPending(id, true)
        insertOutbox(entry)
    }

    /**
     * Replace server data in ONE transaction, so observers never see an empty list
     * in between. Rows with unsynced local changes are kept.
     */
    @Transaction
    open suspend fun replaceAll(fresh: List<OrderEntity>) {
        val keep = pendingIds().toSet()
        clearSynced()
        upsertAll(fresh.filter { it.id !in keep })
    }
}
