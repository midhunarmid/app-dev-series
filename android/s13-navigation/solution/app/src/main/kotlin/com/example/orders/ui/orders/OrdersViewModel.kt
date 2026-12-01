package com.example.orders.ui.orders

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.orders.data.OrdersRepository
import com.example.orders.model.Order
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

/** One immutable state for the whole screen (session 12, "The shape"). */
data class OrdersUiState(
    val rows: List<OrderRowUi> = emptyList(),
    val query: String = "",
    val loading: Boolean = true,
    /** A one-off message, modelled as state and cleared once shown (session 12, "One-off events"). */
    val message: String? = null,
)

data class OrderRowUi(val order: Order, val isFavourite: Boolean)

class OrdersViewModel(
    private val saved: SavedStateHandle,
    private val repo: OrdersRepository,
) : ViewModel() {

    // The query survives rotation AND process death: it's saved state.
    private val query = saved.getStateFlow(KEY_QUERY, "")
    private val message = MutableStateFlow<String?>(null)

    val state: StateFlow<OrdersUiState> =
        combine(repo.orders(), repo.favourites(), query, message) { orders, favs, q, msg ->
            OrdersUiState(
                rows = orders
                    .filter { q.isBlank() || it.title.contains(q.trim(), ignoreCase = true) }
                    .map { OrderRowUi(it, isFavourite = it.id in favs) },
                query = q,
                loading = false,
                message = msg,
            )
        }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), OrdersUiState())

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
