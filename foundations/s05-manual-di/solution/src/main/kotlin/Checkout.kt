/*
 * Session 5: the same checkout, with dependencies passed in. Compare with ../starter.
 * No framework: a constructor that asks, and a container that answers.
 */
package checkout

import java.time.Clock
import java.time.Instant

/** Depend on what you need, not how it's built (session 3's D, session 5's whole point). */
interface PaymentClient {
    fun charge(amountMinor: Long, card: String): Boolean
}

interface Analytics {
    fun track(event: String)
}

class HttpPaymentClient(private val baseUrl: String) : PaymentClient {
    override fun charge(amountMinor: Long, card: String): Boolean =
        TODO("call $baseUrl in a real app")
}

class LogcatAnalytics : Analytics {
    override fun track(event: String) = println("analytics: $event")
}

data class Receipt(val orderId: String, val amountMinor: Long, val paidAt: Instant)

/** Constructor injection: everything it needs is visible in one place. */
class CheckoutService(
    private val payments: PaymentClient,
    private val analytics: Analytics,
    private val clock: Clock,
) {
    fun checkout(orderId: String, amountMinor: Long, card: String): Receipt? {
        val ok = payments.charge(amountMinor, card)
        return if (ok) {
            analytics.track("checkout_paid")
            Receipt(orderId, amountMinor, Instant.now(clock))
        } else {
            analytics.track("checkout_declined")
            null
        }
    }
}

/**
 * A hand-written container: builds the graph once, owns the lifetimes.
 * Hilt (session 17) writes this class for you.
 */
class AppContainer(baseUrl: String) {
    // App-wide singletons: created once, shared.
    private val payments: PaymentClient by lazy { HttpPaymentClient(baseUrl) }
    private val analytics: Analytics by lazy { LogcatAnalytics() }
    private val clock: Clock = Clock.systemUTC()

    // A factory: a new service each time it's asked for.
    fun checkoutService() = CheckoutService(payments, analytics, clock)
}
