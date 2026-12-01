package com.example.orders.data

import com.example.orders.model.OrderStatus
import com.example.orders.network.buildOrdersApi
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test

/**
 * Replays the mock server's awkward data against the real Retrofit + Json + mapper stack.
 * These are the regression tests for the session 15 warm-up incident.
 */
class NetworkOrdersRepositoryTest {
    private lateinit var server: MockWebServer
    private lateinit var repo: NetworkOrdersRepository

    @Before fun setUp() {
        server = MockWebServer().apply { start() }
        repo = NetworkOrdersRepository(buildOrdersApi(server.url("/").toString(), "test", debug = false))
    }

    @After fun tearDown() = server.shutdown()

    private fun page(vararg orders: String) = MockResponse().setResponseCode(200)
        .setBody("""{"page":1,"has_more":false,"items":[${orders.joinToString(",")}]}""")

    private fun order(id: String, status: String, extra: String = "") =
        """{"id":"$id","order_number":"A-$id","title":"Tea","status":"$status","total_minor":19900,
           "currency":"INR","placed_at":"2026-11-07T08:40:00Z"$extra}"""

    @Test fun unknownStatusBecomesProcessingInsteadOfCrashing() = runTest {
        server.enqueue(page(order("1003", "on_hold")))
        assertEquals(RefreshResult.Done, repo.refresh())
        assertEquals(OrderStatus.Processing, repo.orders().first().single().status)
    }

    @Test fun missingOptionalFieldsAndUnknownKeysAreFine() = runTest {
        server.enqueue(page(order("1004", "delivered", ""","tracking_url":null,"extra_field_from_new_backend":{"tier":"gold"}""")))
        assertEquals(RefreshResult.Done, repo.refresh())
        assertEquals("A-1004", repo.orders().first().single().number)
    }

    @Test fun anUnusableOrderIsDroppedNotCrashedOn() = runTest {
        server.enqueue(page(order("1", "placed"), order("2", "placed", ""","currency":"NOT-A-CURRENCY"""")))
        repo.refresh()
        assertEquals(listOf("1"), repo.orders().first().map { it.id })
    }

    @Test fun cancellingAShippedOrderMeansAlreadyShipped() = runTest {
        server.enqueue(MockResponse().setResponseCode(409).setBody("""{"code":"already_shipped"}"""))
        assertEquals(CancelOutcome.AlreadyShipped, repo.cancel("1001"))
    }

    @Test fun noServerMeansOffline() = runTest {
        server.shutdown()
        assertEquals(RefreshResult.Offline, repo.refresh())
    }
}
