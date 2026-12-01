package com.example.orders.ui.orders

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.orders.data.OrdersRepository
import com.example.orders.data.RefreshResult
import com.example.orders.model.Order
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.onStart
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import com.example.orders.di.IsOnline
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject

data class OrdersUiState(
    val rows: List<OrderRowUi> = emptyList(),
    val query: String = "",
    val loading: Boolean = true,
    val refreshing: Boolean = false,
    /** Session 16: show what we have, and say we're offline. Never a spinner over good data. */
    val offline: Boolean = false,
    val message: String? = null,
)

data class OrderRowUi(val order: Order, val isFavourite: Boolean)

@HiltViewModel
class OrdersViewModel @Inject constructor(
    private val saved: SavedStateHandle,
    private val repo: OrdersRepository,
    @IsOnline online: Flow<Boolean> = flowOf(true),
) : ViewModel() {

    private val query = saved.getStateFlow(KEY_QUERY, "")
    private val message = MutableStateFlow<String?>(null)
    private val refreshing = MutableStateFlow(false)

    private data class Status(val message: String?, val refreshing: Boolean, val online: Boolean)

    private val status = combine(message, refreshing, online.onStart { emit(true) }, ::Status)

    val state: StateFlow<OrdersUiState> =
        combine(
            repo.orders().onStart { emit(emptyList()) },
            repo.favourites(), query, status,
        ) { orders, favs, q, st ->
            val msg = st.message
            val busy = st.refreshing
            OrdersUiState(
                rows = orders
                    .filter { q.isBlank() || it.title.contains(q.trim(), ignoreCase = true) }
                    .map { OrderRowUi(it, isFavourite = it.id in favs) },
                query = q,
                loading = orders.isEmpty() && busy,
                refreshing = busy,
                offline = !st.online,
                message = msg,
            )
        }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), OrdersUiState())

    init { refresh() }

    fun refresh() {
        viewModelScope.launch {
            refreshing.value = true
            message.value = when (repo.refresh()) {
                RefreshResult.Done -> null
                RefreshResult.Offline -> "Couldn't reach the server. Showing saved orders."
                RefreshResult.Failed -> "Couldn't load orders. Try again."
            }
            refreshing.value = false
        }
    }

    fun onQueryChange(q: String) {
        saved[KEY_QUERY] = q
    }

    fun onToggleFavourite(id: String) {
        viewModelScope.launch {
            val wasFavourite = state.value.rows.any { it.order.id == id && it.isFavourite }
            repo.toggleFavourite(id)
            message.value = if (wasFavourite) "Removed from favourites" else "Saved to favourites"
        }
    }

    fun onMessageShown() {
        message.value = null
    }

    private companion object {
        const val KEY_QUERY = "query"
    }
}
