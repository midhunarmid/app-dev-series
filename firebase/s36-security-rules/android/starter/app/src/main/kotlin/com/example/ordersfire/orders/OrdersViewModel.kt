package com.example.ordersfire.orders

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.ordersfire.auth.SessionUser
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn

sealed interface OrdersUi {
    data object Loading : OrdersUi
    data object SignedOut : OrdersUi
    data class Loaded(val view: OrdersView) : OrdersUi
    data class Failed(val error: Throwable) : OrdersUi
}

@OptIn(ExperimentalCoroutinesApi::class)
class OrdersViewModel(source: OrdersSource, user: Flow<SessionUser?>) : ViewModel() {
    val filter = MutableStateFlow<OrderStatus?>(null)

    /** A new user or filter cancels the old Firestore listener (flatMapLatest). */
    val state: StateFlow<OrdersUi> = combine(user, filter) { u, f -> u to f }
        .flatMapLatest { (u, f) ->
            if (u == null || u.isAnonymous) flowOf(OrdersUi.SignedOut)
            else source.watchMine(u.uid, f)
                .map<OrdersView, OrdersUi> { OrdersUi.Loaded(it) }
                .catch { emit(OrdersUi.Failed(it)) } // e.g. permission-denied
        }
        // Survives rotation, stops 5 s after the app goes to the background.
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), OrdersUi.Loading)
}