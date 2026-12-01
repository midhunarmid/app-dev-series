/*
 * Session 7 exercise: spot the bug in five async snippets.
 * Each one compiles and "mostly works". Each has a test in src/test that exposes the bug.
 * Run: ./gradlew test   (all five fail in the starter)
 * For each: name the bug, explain what users would see, then fix it.
 */
package asyncbugs

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

// --- Bug 1 -------------------------------------------------------------------
/** Loads a profile and the orders for a dashboard. Why does it take twice as long as it should? */
suspend fun loadDashboard(profile: suspend () -> String, orders: suspend () -> List<String>): Pair<String, List<String>> =
    coroutineScope {
        val p = async { profile() }.await()
        val o = async { orders() }.await()
        p to o
    }

// --- Bug 2 -------------------------------------------------------------------
/** Saves a draft. Leaving the screen should stop the work. Does it? */
@OptIn(kotlinx.coroutines.DelicateCoroutinesApi::class)
fun saveDraftWhileOnScreen(screenScope: CoroutineScope, save: suspend () -> Unit): Job =
    GlobalScope.launch { save() }

// --- Bug 3 -------------------------------------------------------------------
/** Tries to load, reporting failures. What happens when the screen is closed mid-load? */
suspend fun loadOrReport(load: suspend () -> String, report: (Throwable) -> Unit): String? =
    runCatching { load() }
        .onFailure(report)
        .getOrNull()

// --- Bug 4 -------------------------------------------------------------------
/** Counts items processed by 100 parallel workers. Why is the total sometimes wrong? */
suspend fun countInParallel(workers: Int = 100, perWorker: Int = 1_000): Int {
    var total = 0
    withContext(Dispatchers.Default) {
        repeat(workers) {
            launch { repeat(perWorker) { total++ } }
        }
    }
    return total
}

// --- Bug 5 -------------------------------------------------------------------
/** Collects two flows to update a screen. Why does the second one never update anything? */
fun CoroutineScope.observeBoth(cart: Flow<Int>, user: Flow<String>, onCart: (Int) -> Unit, onUser: (String) -> Unit): Job =
    launch {
        cart.collect { onCart(it) }
        user.collect { onUser(it) }
    }

// Keeps the delay import used for the exercise.
internal suspend fun pause() = delay(1)
