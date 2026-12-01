package com.example.orders.sync

import com.example.orders.data.FakeOrderDao
import com.example.orders.db.OrderEntity
import com.example.orders.db.OutboxEntity
import com.example.orders.network.buildOrdersApi
import kotlinx.coroutines.test.runTest
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class OutboxFlusherTest {
    private lateinit var server: MockWebServer
    private val dao = FakeOrderDao()
    private lateinit var flusher: OutboxFlusher

    @Before fun setUp() = runTest {
        server = MockWebServer().apply { start() }
        flusher = OutboxFlusher(dao, buildOrdersApi(server.url("/").toString(), "test", false))
        dao.upsertAll(listOf(OrderEntity("1001", "A-1001", "Tea", "Shipped", 100, "INR", 0, isFavourite = true, pending = true)))
        dao.insertOutbox(OutboxEntity(id = "key-1", type = "favourite", orderId = "1001", favourite = true, createdAt = 1))
    }

    @After fun tearDown() = runCatching { server.shutdown() }.let { }

    @Test fun successClearsTheQueueAndSendsTheIdempotencyKey() = runTest {
        server.enqueue(MockResponse().setResponseCode(204))
        assertEquals(FlushResult.Done, flusher.flush())
        assertTrue(dao.outbox().isEmpty())
        assertFalse(dao.rows.value.single().pending)
        assertEquals("key-1", server.takeRequest().getHeader("Idempotency-Key"))
    }

    @Test fun offlineAsksToRetryAndKeepsTheChange() = runTest {
        server.shutdown()
        assertEquals(FlushResult.Retry, flusher.flush())
        assertEquals(1, dao.outbox().single().attempts)
        assertTrue(dao.rows.value.single().isFavourite) // still shown as the user left it
    }

    @Test fun aRejectedChangeIsRevertedAndDoesNotBlockTheQueue() = runTest {
        server.enqueue(MockResponse().setResponseCode(422))
        assertEquals(FlushResult.Rejected(listOf("1001")), flusher.flush())
        assertTrue(dao.outbox().isEmpty())
        assertFalse(dao.rows.value.single().isFavourite)
    }
}
