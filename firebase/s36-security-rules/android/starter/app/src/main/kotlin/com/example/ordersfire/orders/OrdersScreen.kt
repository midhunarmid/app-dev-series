package com.example.ordersfire.orders

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.FilterChip
import androidx.compose.material3.ListItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle

@Composable
fun OrdersScreen(vm: OrdersViewModel, onSignIn: () -> Unit, onAccount: () -> Unit, onOpen: (String) -> Unit) {
    val state by vm.state.collectAsStateWithLifecycle()
    val filter by vm.filter.collectAsStateWithLifecycle()
    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("My orders", style = MaterialTheme.typography.headlineSmall)
            TextButton(onClick = onAccount) { Text("Account") }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            listOf(null, OrderStatus.PLACED, OrderStatus.ON_HOLD, OrderStatus.SHIPPED).forEach { s ->
                FilterChip(selected = filter == s, onClick = { vm.filter.value = s },
                    label = { Text(s?.let(::labelFor) ?: "All") })
            }
        }
        when (val s = state) {
            OrdersUi.Loading -> Text("Loading…")
            OrdersUi.SignedOut -> TextButton(onClick = onSignIn) { Text("Sign in to see your orders") }
            is OrdersUi.Failed -> Text("Couldn’t load orders: ${s.error.message}")
            is OrdersUi.Loaded -> {
                if (s.view.offline) Text("Offline. Showing saved orders.")
                LazyColumn {
                    items(s.view.orders, key = { it.id }) { order ->
                        ListItem(
                            headlineContent = { Text("${order.number} · ${order.firstItemName}") },
                            supportingContent = {
                                Text(if (order.syncing) "Waiting to sync" else labelFor(order.status))
                            },
                            trailingContent = { Text(formatMoney(order.totalMinor, order.currency)) },
                            modifier = Modifier.clickable { onOpen(order.id) },
                        )
                    }
                }
            }
        }
    }
}

fun labelFor(status: OrderStatus) = when (status) {
    OrderStatus.PLACED -> "Placed"
    OrderStatus.ON_HOLD -> "On hold"
    OrderStatus.SHIPPED -> "Shipped"
    OrderStatus.DELIVERED -> "Delivered"
    OrderStatus.CANCELLED -> "Cancelled"
    OrderStatus.UNKNOWN -> "Updating…"
}