package com.example.ordersfire.orders

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class OrderDocTest {
    private val doc = OrderDoc(
        id = "o1", ownerId = "alice", number = "A-1042", status = "on_hold",
        items = listOf(ItemDoc("p_01", "Green tea", 2, 899), ItemDoc("p_03", "Teapot", 1, 2800)),
        itemCount = 2, totalMinor = 4598,
    )

    @Test fun `maps to the domain`() {
        val order = doc.toDomain()
        assertEquals(OrderStatus.ON_HOLD, order.status)
        assertEquals("Green tea", order.firstItemName)
        assertEquals(4598L, order.totalMinor)
    }

    @Test fun `unknown statuses and missing fields don't crash old apps`() {
        val order = OrderDoc(id = "o2", status = "returned_to_sender").toDomain()
        assertEquals(OrderStatus.UNKNOWN, order.status)
        assertTrue(order.items.isEmpty())
        assertNull(order.note)
        assertEquals("?", order.number)
    }

    @Test fun `a new order has exactly the fields the rules allow`() {
        val map = doc.toDomain().toCreateMap()
        assertEquals(CREATE_FIELDS, map.keys)
        assertEquals("placed", map["status"])
        assertEquals(4598L, map["totalMinor"])
    }

    @Test fun `money is formatted from cents`() = assertEquals("€45.98", formatMoney(4598, "EUR"))
}