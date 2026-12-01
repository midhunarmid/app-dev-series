package com.example.orders.ui.detail

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.createSavedStateHandle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.orders.data.AppGraph
import com.example.orders.model.OrderStatus
import com.example.orders.model.sampleOrders
import com.example.orders.ui.theme.AppTheme

@Composable
fun OrderDetailRoute(
    onBack: () -> Unit,
    vm: OrderDetailViewModel = viewModel {
        OrderDetailViewModel(createSavedStateHandle(), AppGraph.ordersRepository)
    },
) {
    val state by vm.state.collectAsStateWithLifecycle()
    val message by vm.message.collectAsStateWithLifecycle()
    OrderDetailScreen(state, onBack, message, onCancel = vm::cancel)
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OrderDetailScreen(
    state: OrderDetailUiState,
    onBack: () -> Unit,
    message: String? = null,
    onCancel: () -> Unit = {},
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text((state as? OrderDetailUiState.Loaded)?.order?.number ?: "Order") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
            )
        },
    ) { padding ->
        Box(Modifier.padding(padding).fillMaxSize().padding(16.dp)) {
            when (state) {
                OrderDetailUiState.Loading ->
                    CircularProgressIndicator(Modifier.align(Alignment.Center))
                is OrderDetailUiState.NotFound ->
                    Text("We couldn't find order ${state.orderId}.", Modifier.align(Alignment.Center))
                is OrderDetailUiState.Loaded -> Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    val o = state.order
                    Text(o.title, style = MaterialTheme.typography.headlineSmall)
                    Text("Status: ${o.status}")
                    Text("Placed: ${o.placedLabel}")
                    Text("Total: ${o.total.format()}", style = MaterialTheme.typography.titleMedium)
                    if (o.status == OrderStatus.Placed || o.status == OrderStatus.Shipped) {
                        // Shipped orders get a 409 from the server: try it on A-1001.
                        OutlinedButton(onClick = onCancel) { Text("Cancel order") }
                    }
                    if (message != null) Text(message, color = MaterialTheme.colorScheme.primary)
                }
            }
        }
    }
}

@Preview(showBackground = true)
@Composable
private fun OrderDetailPreview() {
    AppTheme { OrderDetailScreen(OrderDetailUiState.Loaded(sampleOrders[0]), onBack = {}) }
}
