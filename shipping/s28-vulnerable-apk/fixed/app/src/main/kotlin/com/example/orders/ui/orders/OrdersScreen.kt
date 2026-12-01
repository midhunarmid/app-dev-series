package com.example.orders.ui.orders

import android.content.res.Configuration.UI_MODE_NIGHT_YES
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FloatingActionButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import com.example.orders.ui.theme.AppTheme

/**
 * Session 11 exercise: an order history screen.
 * Scaffold gives the slots; the inner padding MUST be applied, or the
 * first row hides under the top bar (session 11, "Scaffold" slide).
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OrdersScreen(orders: List<Order>, onNewOrder: () -> Unit = {}) {
    Scaffold(
        topBar = { TopAppBar(title = { Text("Orders") }) },
        floatingActionButton = {
            FloatingActionButton(onClick = onNewOrder) {
                Icon(Icons.Default.Add, contentDescription = "New order")
            }
        },
    ) { padding ->
        if (orders.isEmpty()) {
            EmptyOrders(Modifier.padding(padding))
        } else {
            OrderList(orders, Modifier.padding(padding))
        }
    }
}

@Composable
fun OrderList(orders: List<Order>, modifier: Modifier = Modifier) {
    LazyColumn(modifier = modifier, contentPadding = PaddingValues(bottom = 88.dp)) {
        item {
            Text(
                "Recent orders",
                style = MaterialTheme.typography.titleSmall,
                modifier = Modifier.padding(start = 16.dp, top = 16.dp, bottom = 4.dp),
            )
        }
        // Always key items by a stable ID (session 11, "Lists" slide).
        items(orders, key = { it.id }) { order ->
            OrderRow(order)
            HorizontalDivider()
        }
    }
}

@Composable
private fun EmptyOrders(modifier: Modifier = Modifier) {
    Box(modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Text("No orders yet", style = MaterialTheme.typography.bodyLarge)
    }
}

@Preview(name = "Light", showBackground = true)
@Preview(name = "Dark", uiMode = UI_MODE_NIGHT_YES, showBackground = true)
@Preview(name = "Large font", fontScale = 1.8f, showBackground = true)
@Composable
private fun OrdersScreenPreview() {
    AppTheme { OrdersScreen(sampleOrders.take(6)) }
}

@Preview(name = "Empty", showBackground = true)
@Composable
private fun OrdersScreenEmptyPreview() {
    AppTheme { OrdersScreen(emptyList()) }
}
