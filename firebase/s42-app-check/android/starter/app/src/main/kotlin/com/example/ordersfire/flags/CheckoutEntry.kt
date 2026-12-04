package com.example.ordersfire.flags

import android.widget.Toast
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.ordersfire.orders.OrderItem
import com.example.ordersfire.orders.OrdersFunctions
import com.example.ordersfire.orders.PlaceResult
import com.example.ordersfire.telemetry.Analytics
import com.example.ordersfire.telemetry.AnalyticsEvent
import kotlinx.coroutines.launch
import java.util.UUID

/**
 * "Order green tea": the new checkout (placeOrder on the server) sits behind a flag.
 * Flip new_checkout off in the console and this falls back within seconds.
 */
@Composable
fun CheckoutEntry(vm: CheckoutEntryViewModel, functions: OrdersFunctions, analytics: Analytics) {
    val destination by vm.destination.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    Button(modifier = Modifier.padding(horizontal = 16.dp), onClick = {
        scope.launch {
            val message = when (destination) {
                Destination.NewCheckout -> {
                    val item = OrderItem("p_01", "Green tea", 1, 899)
                    val result = functions.placeOrder(UUID.randomUUID().toString(), listOf(item))
                    if (result == PlaceResult.PLACED) {
                        analytics.log(AnalyticsEvent.OrderPlaced(items = 1, valueMinor = 899, currency = "EUR"))
                    }
                    "New checkout: ${result.name.lowercase()}"
                }
                Destination.OldCheckout -> "The new checkout is switched off right now."
            }
            Toast.makeText(context, message, Toast.LENGTH_SHORT).show()
        }
    }) { Text(if (destination == Destination.NewCheckout) "Order green tea" else "Order green tea (classic)") }
}
