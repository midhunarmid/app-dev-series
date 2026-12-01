package checkout

import java.time.Clock
import java.time.Instant
import java.time.ZoneOffset
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

/** Fakes: tiny, hand-written, and exactly as predictable as the test needs. */
class FakePayments(private val approve: Boolean) : PaymentClient {
    val charged = mutableListOf<Long>()
    override fun charge(amountMinor: Long, card: String): Boolean { charged += amountMinor; return approve }
}

class FakeAnalytics : Analytics {
    val events = mutableListOf<String>()
    override fun track(event: String) { events += event }
}

class CheckoutServiceTest {
    private val fixedClock = Clock.fixed(Instant.parse("2026-11-25T10:00:00Z"), ZoneOffset.UTC)

    @Test fun approvedPaymentGivesAReceiptStampedWithTheClock() {
        val analytics = FakeAnalytics()
        val service = CheckoutService(FakePayments(approve = true), analytics, fixedClock)

        val receipt = service.checkout("A-1001", 34_900, "4242")

        assertEquals(Receipt("A-1001", 34_900, Instant.parse("2026-11-25T10:00:00Z")), receipt)
        assertEquals(listOf("checkout_paid"), analytics.events)
    }

    @Test fun declinedPaymentGivesNoReceipt() {
        val analytics = FakeAnalytics()
        val service = CheckoutService(FakePayments(approve = false), analytics, fixedClock)

        assertNull(service.checkout("A-1002", 49_900, "0000"))
        assertEquals(listOf("checkout_declined"), analytics.events)
    }
}
