package com.example.ordersfire.flags

import com.example.ordersfire.telemetry.AnalyticsEvent
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Before
import org.junit.Test

class FakeFlags(newCheckout: Boolean, assistant: Boolean = false) : FeatureFlags {
    override val newCheckout = MutableStateFlow(newCheckout)
    override val assistantEnabled = MutableStateFlow(assistant)
    override val assistantModel = "gemini-2.5-flash"
}

@OptIn(ExperimentalCoroutinesApi::class)
class CheckoutEntryViewModelTest {
    @Before fun setUp() = Dispatchers.setMain(UnconfinedTestDispatcher())
    @After fun tearDown() = Dispatchers.resetMain()

    @Test fun `flag on opens the new checkout`() = runTest {
        val vm = CheckoutEntryViewModel(FakeFlags(newCheckout = true))
        assertEquals(Destination.NewCheckout, vm.destination.value)
    }

    @Test fun `the kill switch falls back while the screen is open`() = runTest {
        val flags = FakeFlags(newCheckout = true)
        val vm = CheckoutEntryViewModel(flags)
        flags.newCheckout.value = false // flipped in the console
        assertEquals(Destination.OldCheckout, vm.destination.value)
    }

    @Test fun `new features are off by default`() = assertFalse(FLAG_DEFAULTS["new_checkout"] as Boolean)

    @Test fun `events use recommended names and carry no personal data`() {
        val placed = AnalyticsEvent.OrderPlaced(items = 2, valueMinor = 4598, currency = "EUR")
        assertEquals("purchase", placed.name)
        assertEquals(45.98, placed.params["value"])
        listOf(placed, AnalyticsEvent.OrderCancelled("placed"), AnalyticsEvent.ShippingAlertsEnabled).forEach {
            assert(Regex("^[a-z][a-z0-9_]{0,39}$").matches(it.name))
            assert(it.params.keys.none { k -> k in setOf("email", "name", "address") })
        }
    }
}
