package com.example.ordersfire.orders

import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class OrdersFunctionsTest {
    private fun failingWith(code: String) = OrdersFunctions { _, _, _ -> throw CallFailed(code) }

    @Test fun `a shipped order says so, instead of failing`() = runTest {
        assertEquals(CancelResult.SHIPPED, failingWith("FAILED_PRECONDITION").cancel("o1"))
        assertEquals("This order has already shipped.", describeCancel(CancelResult.SHIPPED))
    }

    @Test fun `offline and unknown errors map to results`() = runTest {
        assertEquals(CancelResult.OFFLINE, failingWith("UNAVAILABLE").cancel("o1"))
        assertEquals(CancelResult.FAILED, failingWith("INTERNAL").cancel("o1"))
    }

    @Test fun `placeOrder sends IDs and quantities only, with a single-use token`() = runTest {
        var sent: Map<String, Any>? = null
        var limited = false
        val functions = OrdersFunctions { _, data, limitedUse -> sent = data; limited = limitedUse }
        val item = OrderItem("p_01", "Green tea", 2, 899)

        assertEquals(PlaceResult.PLACED, functions.placeOrder("client-made-1", listOf(item)))
        assertEquals(mapOf("orderId" to "client-made-1",
            "items" to listOf(mapOf("productId" to "p_01", "qty" to 2))), sent)
        assertTrue(limited)
    }
}
