package asyncbugs

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@OptIn(ExperimentalCoroutinesApi::class)
class AsyncBugsTest {

    @Test fun bug1_profileAndOrdersLoadInParallel() = runTest {
        loadDashboard(
            profile = { delay(300); "Asha" },
            orders = { delay(300); listOf("A-1001") },
        )
        assertEquals(300, currentTime, "Both calls should run at the same time (virtual ms)")
    }

    @Test fun bug2_leavingTheScreenCancelsTheSave() = runTest {
        val screenJob = Job()
        val screen = CoroutineScope(screenJob + StandardTestDispatcher(testScheduler))
        val save = saveDraftWhileOnScreen(screen) { delay(1_000) }
        screenJob.cancel() // the user leaves the screen
        val stopped = save.isCancelled
        save.cancel() // tidy up, in case it escaped the screen's scope
        assertTrue(stopped, "The work should belong to the screen's scope and stop with it")
    }

    @Test fun bug3_cancellationIsNotReportedAsAnError() = runTest {
        val reported = mutableListOf<Throwable>()
        val job = launch { loadOrReport(load = { awaitCancellation() }, report = { reported += it }) }
        advanceUntilIdle()
        job.cancel()
        job.join()
        assertTrue(reported.none { it is CancellationException }, "Closing a screen is not an error")
    }

    @Test fun bug4_parallelCountIsExact() = runTest {
        repeat(5) { assertEquals(100_000, countInParallel()) }
    }

    @Test fun bug5_bothFlowsUpdateTheScreen() = runTest {
        val cart = MutableStateFlow(1)
        val user = MutableStateFlow("Asha")
        var lastUser = ""
        val job = observeBoth(cart, user, onCart = {}, onUser = { lastUser = it })
        advanceUntilIdle()
        assertEquals("Asha", lastUser, "The user flow should be collected too")
        job.cancel()
    }
}
