package com.example.orders.ui.search

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.orders.data.AppGraph
import com.example.orders.ui.orders.OrderRow
import com.example.orders.ui.orders.SearchBox

@Composable
fun SearchRoute(
    onOpen: (String) -> Unit,
    onBack: () -> Unit,
    vm: SearchViewModel = viewModel { SearchViewModel(AppGraph.searchRepository) },
) {
    val query by vm.currentQuery.collectAsStateWithLifecycle()
    val results by vm.results.collectAsStateWithLifecycle()
    SearchScreen(query, results, vm::onQueryChange, onOpen, onBack)
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SearchScreen(
    query: String,
    results: SearchUi,
    onQueryChange: (String) -> Unit,
    onOpen: (String) -> Unit,
    onBack: () -> Unit,
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Search") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
            )
        },
    ) { padding ->
        Column(Modifier.padding(padding)) {
            SearchBox(query, onQueryChange, Modifier.padding(16.dp))
            Box(Modifier.fillMaxSize()) {
                when (results) {
                    SearchUi.Idle -> Text("Type at least two letters", Modifier.align(Alignment.Center))
                    SearchUi.Loading -> CircularProgressIndicator(Modifier.align(Alignment.Center))
                    SearchUi.Error -> Text("Search failed. Try again.", Modifier.align(Alignment.Center))
                    is SearchUi.Results -> LazyColumn {
                        items(results.orders, key = { it.id }) { order ->
                            OrderRow(order, Modifier.clickable { onOpen(order.id) })
                            HorizontalDivider()
                        }
                    }
                }
            }
        }
    }
}
