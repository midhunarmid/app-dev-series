package com.example.ordersfire

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.lifecycleScope
import com.example.ordersfire.auth.AuthRepository
import com.example.ordersfire.cart.FirestoreCartStore
import com.example.ordersfire.nav.Route
import com.example.ordersfire.nav.guard
import com.example.ordersfire.ui.AccountScreen
import com.example.ordersfire.orders.OrderDetailScreen
import com.example.ordersfire.orders.OrdersRepository
import com.example.ordersfire.orders.OrdersScreen
import com.example.ordersfire.orders.OrdersViewModel
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.ordersfire.ui.LoginScreen
import com.google.firebase.Firebase
import com.google.firebase.auth.auth
import com.google.firebase.firestore.firestore
import com.google.firebase.storage.storage
import com.google.firebase.functions.functions
import com.example.ordersfire.orders.OrdersFunctions
import com.example.ordersfire.photos.PhotoRepository
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        val carts = FirestoreCartStore(Firebase.firestore)
        val auth = AuthRepository(Firebase.auth, carts, lifecycleScope)
        val orders = OrdersRepository(Firebase.firestore)
        val photos = PhotoRepository(Firebase.storage, Firebase.firestore)
        val functions = OrdersFunctions.firebase(Firebase.functions(REGION))
        lifecycleScope.launch { auth.ensureGuest() } // guests first

        setContent {
            MaterialTheme {
                Surface(Modifier.safeDrawingPadding()) {
                    val user by auth.user.collectAsStateWithLifecycle()
                    var route by rememberSaveable(stateSaver = RouteSaver) { mutableStateOf<Route>(Route.Home) }
                    when (val shown = guard(route, user)) {
                        Route.Home -> OrdersScreen(
                            vm = viewModel { OrdersViewModel(orders, auth.user) },
                            onSignIn = { route = Route.Login() },
                            onAccount = { route = Route.Account },
                            onOpen = { route = Route.Order(it) },
                        )
                        is Route.Order -> OrderDetailScreen(orders, photos, functions, shown.id, onBack = { route = Route.Home })
                        is Route.Login -> LoginScreen(auth, this@MainActivity,
                            onDone = { route = shown.from ?: Route.Home })
                        Route.Account -> AccountScreen(user, auth, onNavigate = { route = it })
                    }
                }
            }
        }
    }
}