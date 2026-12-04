package com.example.ordersfire.push

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class PushLinksTest {
    @Test fun `our order links open the order`() =
        assertEquals("Xq3k9", orderIdFromLink("https://shop.example.com/orders/Xq3k9"))

    @Test fun `anything else is ignored`() {
        assertNull(orderIdFromLink(null))
        assertNull(orderIdFromLink("https://evil.example.net/orders/1"))
        assertNull(orderIdFromLink("http://shop.example.com/orders/1"))
        assertNull(orderIdFromLink("https://shop.example.com/admin"))
        assertNull(orderIdFromLink("not a url"))
    }
}
