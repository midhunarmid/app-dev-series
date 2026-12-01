package com.example.orders.data

import com.example.orders.db.OrderDao
import com.example.orders.db.OrderEntity
import com.example.orders.db.OutboxEntity
import com.example.orders.network.buildOrdersApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.test.runTest
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** An in-memory stand-in for the Room DAO, so the repository can be tested on the JVM. */
class FakeOrderDao : OrderDao() {
    val rows = MutableStateFlow<List<OrderEntity>>(emptyList())
    override fun observeAll(): Flow<List<OrderEntity>> = rows.map { it.sortedByDescending(OrderEntity::placedOnEpochDay) }
    override fun observe(id: String): Flow<OrderEntity?> = rows.map { r -> r.firstOrNull { it.id == id } }
    override fun observeFavouriteIds(): Flow<List<String>> = rows.map { r -> r.filter { it.isFavourite }.map { it.id } }
    override suspend fun upsertAll(orders: List<OrderEntity>) = rows.update { old ->
        (old.filter { o -> orders.none { it.id == o.id } } + orders)
    }
    override suspend fun clearSynced() = rows.update { r -> r.filter { it.pending } }
    override suspend fun isFavourite(id: String): Boolean? = rows.value.firstOrNull { it.id == id }?.isFavourite
    override suspend fun setFavourite(id: String, favourite: Boolean) =
        rows.update { r -> r.map { if (it.id == id) it.copy(isFavourite = favourite) else it } }
    override suspend fun setStatus(id: String, status: String) =
        rows.update { r -> r.map { if (it.id == id) it.copy(status = status) else it } }
    override suspend fun pendingIds(): List<String> = rows.value.filter { it.pending }.map { it.id }

    // Outbox (session 18)
    val outboxRows = MutableStateFlow<List<OutboxEntity>>(emptyList())
    override suspend fun insertOutbox(entry: OutboxEntity) = outboxRows.update { it + entry }
    override suspend fun outbox(): List<OutboxEntity> = outboxRows.value.sortedBy { it.createdAt }
    override fun observeOutboxCount(): Flow<Int> = outboxRows.map { it.size }
    override suspend fun deleteOutbox(id: String) = outboxRows.update { r -> r.filter { it.id != id } }
    override suspend fun bumpAttempts(id: String) =
        outboxRows.update { r -> r.map { if (it.id == id) it.copy(attempts = it.attempts + 1) else it } }
    override suspend fun setPending(id: String, pending: Boolean) =
        rows.update { r -> r.map { if (it.id == id) it.copy(pending = pending) else it } }
}

class OfflineFirstOrdersRepositoryTest {
    private lateinit var server: MockWebServer
    private val dao = FakeOrderDao()
    private lateinit var repo: OfflineFirstOrdersRepository

    @Before fun setUp() {
        server = MockWebServer().apply { start() }
        repo = OfflineFirstOrdersRepository(dao, buildOrdersApi(server.url("/").toString(), "test", false))
    }

    @After fun tearDown() = runCatching { server.shutdown() }.let { }

    private val onePage = MockResponse().setBody(
        """{"items":[{"id":"1001","order_number":"A-1001","title":"Assam tea","status":"shipped",
           "total_minor":34900,"currency":"INR","placed_at":"2026-11-02T09:15:00Z","is_favourite":true}]}""",
    )

    @Test fun refreshWritesIntoTheDatabaseAndScreensReadFromIt() = runTest {
        server.enqueue(onePage)
        assertEquals(RefreshResult.Done, repo.refresh())
        assertEquals(listOf("A-1001"), repo.orders().first().map { it.number })
        assertEquals(setOf("1001"), repo.favourites().first())
    }

    @Test fun goingOfflineKeepsTheSavedOrders() = runTest {
        server.enqueue(onePage)
        repo.refresh()
        server.shutdown()
        assertEquals(RefreshResult.Offline, repo.refresh())
        // The train test: the list is still there.
        assertEquals(1, repo.orders().first().size)
    }

    @Test fun favouritingOfflineUpdatesLocallyAndQueuesTheChange() = runTest {
        server.enqueue(onePage)
        repo.refresh()
        server.shutdown()
        repo.toggleFavourite("1001")
        assertTrue("1001" !in repo.favourites().first())
        assertEquals(1, dao.outbox().size) // waiting for WorkManager
        assertTrue(dao.rows.value.single().pending)
    }
}
