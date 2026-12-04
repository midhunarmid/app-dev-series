package com.example.ordersfire.telemetry

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.IOException

class FakeReporter : ErrorReporter {
    val recorded = mutableListOf<Throwable>()
    override fun record(e: Throwable) { recorded += e }
    override fun log(message: String) = Unit
}

class SafeCallTest {
    private val reporter = FakeReporter()

    @Test fun `success passes the value through`() = runTest {
        assertEquals(NetResult.Ok(42), safeCall(reporter) { 42 })
        assertTrue(reporter.recorded.isEmpty())
    }

    @Test fun `offline is expected - no report`() = runTest {
        assertEquals(NetResult.Offline, safeCall(reporter) { throw IOException("no route") })
        assertTrue(reporter.recorded.isEmpty())
    }

    @Test fun `anything else is reported once`() = runTest {
        assertEquals(NetResult.Failed, safeCall(reporter) { throw IllegalStateException("bad data") })
        assertEquals(1, reporter.recorded.size)
    }

    @Test(expected = CancellationException::class)
    fun `cancellation is never swallowed`() = runTest {
        safeCall(reporter) { throw CancellationException("left the screen") }
    }
}
