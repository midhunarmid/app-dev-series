package com.example.orders.network

import kotlinx.coroutines.CancellationException
import kotlinx.serialization.SerializationException
import retrofit2.HttpException
import retrofit2.Response
import java.io.IOException

/** Exceptions become one sealed result, in one place (session 15, "One wrapper"). */
sealed interface NetResult<out T> {
    data class Ok<T>(val value: T) : NetResult<T>
    data object Offline : NetResult<Nothing>
    data class Http(val code: Int, val error: ApiError?) : NetResult<Nothing>
    data class Unexpected(val cause: Throwable) : NetResult<Nothing>
}

suspend fun <T> safeCall(block: suspend () -> T): NetResult<T> = try {
    NetResult.Ok(block())
} catch (e: CancellationException) {
    throw e // never swallow cancellation (session 14)
} catch (e: IOException) {
    NetResult.Offline
} catch (e: HttpException) {
    NetResult.Http(e.code(), e.response()?.errorBody()?.string()?.let(::parseError))
} catch (e: SerializationException) {
    // A parsing failure is a bug, not a network problem: log it loudly in a real app.
    NetResult.Unexpected(e)
}

/** For endpoints that return Response<T>: turn a non-2xx response into NetResult.Http. */
suspend fun <T> safeResponse(block: suspend () -> Response<T>): NetResult<Response<T>> =
    when (val r = safeCall(block)) {
        is NetResult.Ok ->
            if (r.value.isSuccessful) r
            else NetResult.Http(r.value.code(), r.value.errorBody()?.string()?.let(::parseError))
        else -> r
    }

private fun parseError(body: String): ApiError? =
    runCatching { AppJson.decodeFromString(ApiError.serializer(), body) }.getOrNull()
