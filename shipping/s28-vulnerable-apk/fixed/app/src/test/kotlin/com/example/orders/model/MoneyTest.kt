package com.example.orders.model

import org.junit.Assert.assertEquals
import org.junit.Test
import java.util.Locale

class MoneyTest {
    @Test fun formatsMinorUnitsAsCurrency() {
        assertEquals("$12.50", Money(1250, java.util.Currency.getInstance("USD")).format(Locale.US))
    }

    @Test fun sampleDataHasUniqueIds() {
        // LazyColumn keys must be unique, or Compose throws at runtime.
        assertEquals(sampleOrders.size, sampleOrders.map { it.id }.toSet().size)
    }
}
