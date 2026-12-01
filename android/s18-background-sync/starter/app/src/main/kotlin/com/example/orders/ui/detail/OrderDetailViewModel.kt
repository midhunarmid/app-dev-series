package com.example.orders.ui.detail

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import com.example.orders.data.CancelOutcome
import com.example.orders.data.OrdersRepository
import com.example.orders.model.Order
import com.example.orders.navigation.OrderDetail
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject

sealed interface OrderDetailUiState {
    data object Loading : OrderDetailUiState
    data class Loaded(val order: Order) : OrderDetailUiState
    data class NotFound(val orderId: String) : OrderDetailUiState
}

@HiltViewModel
class OrderDetailViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val repo: OrdersRepository,
) : ViewModel() {

    val orderId: String = orderIdFrom(savedStateHandle)

    val state: StateFlow<OrderDetailUiState> = repo.order(orderId)
        .map { it?.let(OrderDetailUiState::Loaded) ?: OrderDetailUiState.NotFound(orderId) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), OrderDetailUiState.Loading)

    private val _message = MutableStateFlow<String?>(null)
    val message: StateFlow<String?> = _message.asStateFlow()

    /** Session 15: a 409 from the server becomes a message the user understands. */
    fun cancel() {
        viewModelScope.launch {
            _message.value = when (repo.cancel(orderId)) {
                CancelOutcome.Cancelled -> "Order cancelled."
                CancelOutcome.AlreadyShipped -> "This order has already shipped. You can return it once it arrives."
                CancelOutcome.TryAgainOnline -> "You're offline. Try again when you're connected."
                CancelOutcome.Failed -> "Something went wrong. Please try again."
            }
        }
    }

    companion object {
        fun orderIdFrom(handle: SavedStateHandle): String =
            handle.get<String>("orderId") ?: handle.toRoute<OrderDetail>().orderId
    }
}
