package com.example.ordersfire.orders

import org.junit.Assert.assertEquals
import org.junit.Test

class FirestoreErrorsTest {
    @Test fun `the warm-up's denial reads like English`() =
        assertEquals("You don’t have access to this.", describeCode("PERMISSION_DENIED"))

    @Test fun `a missing index isn't blamed on the user`() =
        assertEquals("This view isn’t ready yet. Please try again later.", describeCode("FAILED_PRECONDITION"))

    @Test fun `anything else is generic`() =
        assertEquals("Something went wrong.", describeError(IllegalStateException()))
}
