package com.example.ordersfire.orders

import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.google.firebase.functions.HttpsCallableOptions
import kotlinx.coroutines.tasks.await

enum class CancelResult { CANCELLED, SHIPPED, NOT_FOUND, OFFLINE, FAILED }
enum class PlaceResult { PLACED, OUT_OF_STOCK, OFFLINE, FAILED }

/** Thrown by an invoker when a call fails, carrying the HttpsError code's name. */
class CallFailed(val code: String) : Exception(code)

/** Calls a callable function by name. In the app it's Firebase; in tests, a fake. */
fun interface Invoke {
    suspend operator fun invoke(name: String, data: Map<String, Any>, limitedUseToken: Boolean)
}

/** The decisions the app can't be trusted to make (session 38). Screens get results. */
class OrdersFunctions(private val call: Invoke) {

    suspend fun cancel(orderId: String): CancelResult = try {
        call("cancelOrder", mapOf("orderId" to orderId), limitedUseToken = false)
        CancelResult.CANCELLED
    } catch (e: CallFailed) {
        when (e.code) {
            "FAILED_PRECONDITION" -> CancelResult.SHIPPED
            "NOT_FOUND" -> CancelResult.NOT_FOUND
            "UNAVAILABLE" -> CancelResult.OFFLINE
            else -> CancelResult.FAILED
        }
    }

    /** IDs and quantities only; the order ID is made here, so retries are safe. */
    suspend fun placeOrder(orderId: String, items: List<OrderItem>): PlaceResult = try {
        call("placeOrder", mapOf(
            "orderId" to orderId,
            "items" to items.map { mapOf("productId" to it.productId, "qty" to it.qty) },
        ), limitedUseToken = true) // single-use App Check token (session 42)
        PlaceResult.PLACED
    } catch (e: CallFailed) {
        when (e.code) {
            "FAILED_PRECONDITION" -> PlaceResult.OUT_OF_STOCK
            "UNAVAILABLE" -> PlaceResult.OFFLINE
            else -> PlaceResult.FAILED
        }
    }

    companion object {
        fun firebase(functions: FirebaseFunctions) = OrdersFunctions { name, data, limited ->
            try {
                val options = HttpsCallableOptions.Builder().setLimitedUseAppCheckTokens(limited).build()
                functions.getHttpsCallable(name, options).call(data).await()
            } catch (e: FirebaseFunctionsException) {
                throw CallFailed(e.code.name)
            }
        }
    }
}

fun describeCancel(result: CancelResult) = when (result) {
    CancelResult.CANCELLED -> "Order cancelled."
    CancelResult.SHIPPED -> "This order has already shipped."
    CancelResult.NOT_FOUND -> "We couldn’t find that order."
    CancelResult.OFFLINE -> "You’re offline. Try again when you’re connected."
    CancelResult.FAILED -> "Something went wrong. Please try again."
}
