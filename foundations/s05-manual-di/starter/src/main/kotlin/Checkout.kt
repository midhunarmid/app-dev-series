/*
 * Session 5 exercise: hand-wire this app's object graph.
 *
 * CheckoutService creates everything it needs itself. That makes it impossible to test
 * without a real payment server, a real clock and a real analytics backend.
 *
 * 1. Give every class its dependencies through its constructor (interfaces where useful).
 * 2. Write an AppContainer that builds the whole graph once.
 * 3. Write tests in src/test with fakes: a payment that's declined, a fixed clock.
 */
package checkout

import java.time.Instant

class HttpPaymentClient {
    fun charge(amountMinor: Long, card: String): Boolean {
        // Pretend this calls a real payment provider over the network.
        throw IllegalStateException("No network in tests! (that's the problem)")
    }
}

object Analytics {
    val events = mutableListOf<String>()
    fun track(event: String) { events += event }
}

data class Receipt(val orderId: String, val amountMinor: Long, val paidAt: Instant)

class CheckoutService {
    private val payments = HttpPaymentClient()   // created inside: can't swap it
    private val analytics = Analytics            // a global singleton: shared between tests

    fun checkout(orderId: String, amountMinor: Long, card: String): Receipt? {
        val ok = payments.charge(amountMinor, card)
        val now = Instant.now()                   // a hidden dependency on the real clock
        return if (ok) {
            analytics.track("checkout_paid")
            Receipt(orderId, amountMinor, now)
        } else {
            analytics.track("checkout_declined")
            null
        }
    }
}
