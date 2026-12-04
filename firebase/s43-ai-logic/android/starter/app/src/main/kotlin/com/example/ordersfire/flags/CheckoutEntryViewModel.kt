package com.example.ordersfire.flags

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn

enum class Destination { NewCheckout, OldCheckout }

/** Where "Check out" leads, decided by the flag, live (session 41's warm-up). */
class CheckoutEntryViewModel(flags: FeatureFlags) : ViewModel() {
    val destination: StateFlow<Destination> = flags.newCheckout
        .map { if (it) Destination.NewCheckout else Destination.OldCheckout }
        .stateIn(viewModelScope, SharingStarted.Eagerly,
            if (flags.newCheckout.value) Destination.NewCheckout else Destination.OldCheckout)
}
