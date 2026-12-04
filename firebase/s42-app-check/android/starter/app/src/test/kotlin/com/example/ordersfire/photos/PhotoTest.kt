package com.example.ordersfire.photos

import org.junit.Assert.assertEquals
import org.junit.Test

class PhotoTest {
    @Test fun `a 12 MP photo is decoded at 1600 px on the long side`() =
        assertEquals(1600 to 1200, targetSize(4000, 3000))

    @Test fun `portrait photos keep their shape`() =
        assertEquals(1200 to 1600, targetSize(3000, 4000))

    @Test fun `small photos are never upscaled`() =
        assertEquals(800 to 600, targetSize(800, 600))

    @Test fun `the owner and order are in the path`() =
        assertEquals("users/alice/orders/o1/p1.jpg", photoPath("alice", "o1", "p1"))
}
