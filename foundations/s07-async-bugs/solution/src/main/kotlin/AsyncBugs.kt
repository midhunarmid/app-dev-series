/*
 * Session 7: the five async bugs, fixed. Compare with ../starter.
 */
package asyncbugs

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.concurrent.atomic.AtomicInteger

// --- Bug 1: async immediately followed by await is sequential. ----------------
// Fix: start both, THEN await both.
suspend fun loadDashboard(profile: suspend () -> String, orders: suspend () -> List<String>): Pair<String, List<String>> =
    coroutineScope {
        val p = async { profile() }
        val o = async { orders() }
        p.await() to o.await()
    }

// --- Bug 2: GlobalScope has no owner, so leaving the screen didn't stop it. ---
// Fix: launch in the scope whose lifetime matches the work.
fun saveDraftWhileOnScreen(screenScope: CoroutineScope, save: suspend () -> Unit): Job =
    screenScope.launch { save() }

// --- Bug 3: runCatching also catches CancellationException. --------------------
// Closing the screen was reported as an error, and the coroutine kept going.
// Fix: rethrow cancellation; handle real failures.
suspend fun loadOrReport(load: suspend () -> String, report: (Throwable) -> Unit): String? =
    try {
        load()
    } catch (e: CancellationException) {
        throw e
    } catch (e: Exception) {
        report(e)
        null
    }

// --- Bug 4: total++ from many threads is a data race (read, add, write). ------
// Fix: an atomic (or a Mutex, or have each worker return its count and sum them).
suspend fun countInParallel(workers: Int = 100, perWorker: Int = 1_000): Int {
    val total = AtomicInteger(0)
    withContext(Dispatchers.Default) {
        repeat(workers) {
            launch { repeat(perWorker) { total.incrementAndGet() } }
        }
    }
    return total.get()
}

// --- Bug 5: collect on a hot flow never returns, so the second collect never ran.
// Fix: one launch per collect.
fun CoroutineScope.observeBoth(cart: Flow<Int>, user: Flow<String>, onCart: (Int) -> Unit, onUser: (String) -> Unit): Job =
    launch {
        launch { cart.collect { onCart(it) } }
        launch { user.collect { onUser(it) } }
    }
