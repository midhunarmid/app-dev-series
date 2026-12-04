package com.example.ordersfire.telemetry

import com.google.firebase.Firebase
import com.google.firebase.crashlytics.crashlytics
import kotlinx.coroutines.CancellationException
import java.io.IOException

/** Report through an interface, not from everywhere (session 40). */
interface ErrorReporter {
    fun record(e: Throwable)
    fun log(message: String)
}

class CrashlyticsReporter : ErrorReporter {
    private val c = Firebase.crashlytics
    override fun record(e: Throwable) = c.recordException(e)
    override fun log(message: String) = c.log(message)
}

sealed interface NetResult<out T> {
    data class Ok<T>(val value: T) : NetResult<T>
    data object Offline : NetResult<Nothing>
    data object Failed : NetResult<Nothing>
}

/** Record what you didn't plan for; never swallow cancellation. */
suspend fun <T> safeCall(reporter: ErrorReporter, call: suspend () -> T): NetResult<T> = try {
    NetResult.Ok(call())
} catch (e: CancellationException) {
    throw e                    // how coroutines stop, not an error (session 14)
} catch (e: IOException) {
    NetResult.Offline          // expected: tunnels exist
} catch (e: Exception) {
    reporter.record(e)         // unexpected: worth a report
    NetResult.Failed
}
