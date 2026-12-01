package com.example.orders.ui.orders

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.createSavedStateHandle
import com.example.orders.data.InMemoryOrdersRepository
import com.example.orders.model.sampleOrders
import com.example.orders.ui.theme.AppTheme

/** The route: the only composable that knows about the ViewModel (session 12, "Route and screen"). */
@Composable
fun OrdersRoute(
    vm: OrdersViewModel = viewModel {
        OrdersViewModel(createSavedStateHandle(), InMemoryOrdersRepository())
    },
) {
    val state by vm.state.collectAsStateWithLifecycle()
    OrdersScreen(
        state = state,
        onQueryChange = vm::onQueryChange,
        onToggleFavourite = vm::onToggleFavourite,
        onMessageShown = vm::onMessageShown,
    )
}

/** The screen: completely stateless, so it previews and tests with any state. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OrdersScreen(
    state: OrdersUiState,
    onQueryChange: (String) -> Unit,
    onToggleFavourite: (String) -> Unit,
    onMessageShown: () -> Unit,
) {
    val snackbar = remember { SnackbarHostState() }

    // Keyed on the message: each new message shows once, then is marked handled.
    LaunchedEffect(state.message) {
        val msg = state.message ?: return@LaunchedEffect
        snackbar.showSnackbar(msg)
        onMessageShown()
    }

    Scaffold(
        topBar = { TopAppBar(title = { Text("Orders") }) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Column(Modifier.padding(padding)) {
            SearchBox(state.query, onQueryChange, Modifier.padding(16.dp))
            when {
                state.loading -> Centered { CircularProgressIndicator() }
                state.rows.isEmpty() -> Centered { Text("No orders match “${state.query}”") }
                else -> {
                    val listState = rememberLazyListState()
                    // JANK 1: reads the scroll offset during composition, so the whole
                    // screen recomposes on every pixel of scrolling.
                    val scrolled = listState.firstVisibleItemIndex > 0 || listState.firstVisibleItemScrollOffset > 0
                    if (scrolled) HorizontalDivider(thickness = 2.dp)
                    // JANK 2: sorts 2,000 rows with a slow key on every recomposition.
                    val sorted = state.rows.sortedBy { slowSortKey(it.order.title) }
                    // JANK 3: no keys, so state and animations attach to positions, not orders.
                    LazyColumn(state = listState, contentPadding = PaddingValues(bottom = 24.dp)) {
                    items(sorted) { row ->
                        OrderRow(
                            order = row.order,
                            isFavourite = row.isFavourite,
                            onToggleFavourite = { onToggleFavourite(row.order.id) },
                        )
                        HorizontalDivider()
                    }
                    }
                }
            }
        }
    }
}

/** Stateless: the query lives in the ViewModel (session 12, "Stateful versus stateless"). */
@Composable
fun SearchBox(query: String, onQueryChange: (String) -> Unit, modifier: Modifier = Modifier) {
    OutlinedTextField(
        value = query,
        onValueChange = onQueryChange,
        modifier = modifier.fillMaxWidth(),
        placeholder = { Text("Search orders") },
        leadingIcon = { Icon(Icons.Default.Search, contentDescription = null) },
        singleLine = true,
    )
}

@Composable
private fun Centered(content: @Composable () -> Unit) {
    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { content() }
}

@Preview(showBackground = true)
@Composable
private fun OrdersScreenPreview() {
    AppTheme {
        OrdersScreen(
            state = OrdersUiState(
                rows = sampleOrders.take(5).mapIndexed { i, o -> OrderRowUi(o, isFavourite = i == 1) },
                loading = false,
            ),
            onQueryChange = {}, onToggleFavourite = {}, onMessageShown = {},
        )
    }
}

@Preview(showBackground = true)
@Composable
private fun OrdersScreenLoadingPreview() {
    AppTheme {
        OrdersScreen(OrdersUiState(loading = true), {}, {}, {})
    }
}

@Preview(showBackground = true)
@Composable
private fun OrdersScreenEmptyPreview() {
    AppTheme {
        OrdersScreen(OrdersUiState(query = "xyz", loading = false), {}, {}, {})
    }
}

/** Deliberately slow, to make work-in-composition visible in the profiler. */
fun slowSortKey(title: String): String {
    var s = title
    repeat(200) { s = s.reversed() }
    return s.lowercase()
}