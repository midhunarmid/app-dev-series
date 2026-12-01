package com.example.checkout

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.createSavedStateHandle
import androidx.lifecycle.viewmodel.compose.viewModel

/**
 * Session 10: the "lost checkout form" from the warm-up.
 *
 * Try each change and note what survives:
 *   - rotate the phone
 *   - toggle dark mode
 *   - press Home, then: adb shell am kill com.example.checkout, then reopen from Recents
 *
 * This is the STARTER: the address lives only in the ViewModel, and the promo code in remember.
 * Kill the process and watch them vanish. Then fix it with SavedStateHandle and rememberSaveable.
 */
class CheckoutViewModel(private val saved: SavedStateHandle) : ViewModel() {
    // TODO: this is lost on process death. Move it into SavedStateHandle.
    private val _address = kotlinx.coroutines.flow.MutableStateFlow("")
    val address: kotlinx.coroutines.flow.StateFlow<String> = _address
    fun onAddressChanged(text: String) { _address.value = text }

    // Survives rotation, NOT process death: lives only in memory.
    var cartNote by mutableStateOf("")
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            MaterialTheme { Surface { CheckoutForm() } }
        }
    }
}

@Composable
fun CheckoutForm(vm: CheckoutViewModel = viewModel { CheckoutViewModel(createSavedStateHandle()) }) {
    val address by vm.address.collectAsStateWithLifecycle()
    var promo by remember { mutableStateOf("") }            // TODO: lost on rotation. Fix it.
    var taps by remember { mutableIntStateOf(0) }           // lost on rotation

    Column(
        Modifier.safeDrawingPadding().padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text("Checkout", style = MaterialTheme.typography.headlineSmall)
        OutlinedTextField(address, vm::onAddressChanged, Modifier.fillMaxWidth(),
            label = { Text("Address (ViewModel)") })
        OutlinedTextField(promo, { promo = it }, Modifier.fillMaxWidth(),
            label = { Text("Promo code (remember)") })
        OutlinedTextField(vm.cartNote, { vm.cartNote = it }, Modifier.fillMaxWidth(),
            label = { Text("Gift note (ViewModel only)") })
        Button(onClick = { taps++ }) { Text("Tapped $taps times (remember)") }
        Text(
            "Address and promo survive everything. The gift note survives rotation but not " +
                "process death. The tap counter survives neither.",
            style = MaterialTheme.typography.bodySmall,
        )
    }
}
