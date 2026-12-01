package com.example.orders.ui.detail

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import com.example.orders.data.OrdersRepository
import com.example.orders.model.Order
import com.example.orders.navigation.OrderDetail
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn

sealed interface OrderDetailUiState {
    data object Loading : OrderDetailUiState
    data class Loaded(val order: Order) : OrderDetailUiState
    /** A link is user input: the ID may not exist (session 13, "Deep link gotchas"). */
    data class NotFound(val orderId: String) : OrderDetailUiState
}

/**
 * Reads its argument from SavedStateHandle, where Navigation puts it.
 * That also means it survives process death (session 13, "Reading arguments").
 */
class OrderDetailViewModel(
    savedStateHandle: SavedStateHandle,
    repo: OrdersRepository,
) : ViewModel() {

    val orderId: String = orderIdFrom(savedStateHandle)

    val state: StateFlow<OrderDetailUiState> = repo.order(orderId)
        .map { it?.let(OrderDetailUiState::Loaded) ?: OrderDetailUiState.NotFound(orderId) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), OrderDetailUiState.Loading)

    companion object {
        // In unit tests the handle holds a plain "orderId" key; in the app, Navigation
        // fills it from the typed route.
        fun orderIdFrom(handle: SavedStateHandle): String =
            handle.get<String>("orderId") ?: handle.toRoute<OrderDetail>().orderId
    }
}
