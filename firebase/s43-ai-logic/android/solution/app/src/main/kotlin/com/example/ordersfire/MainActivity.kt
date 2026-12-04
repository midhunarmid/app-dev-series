package com.example.ordersfire

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.safeDrawingPadding
import com.example.ordersfire.flags.CheckoutEntry
import com.example.ordersfire.flags.CheckoutEntryViewModel
import com.example.ordersfire.flags.RemoteConfigFlags
import com.example.ordersfire.telemetry.FirebaseAnalyticsTracker
import com.example.ordersfire.assistant.GeminiAssistantModel
import com.example.ordersfire.assistant.OrderAssistant
import com.example.ordersfire.telemetry.CrashlyticsReporter
import com.google.firebase.remoteconfig.remoteConfig
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.lifecycleScope
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.ordersfire.auth.AuthRepository
import com.example.ordersfire.cart.FirestoreCartStore
import com.example.ordersfire.nav.Route
import com.example.ordersfire.nav.guard
import com.example.ordersfire.orders.OrderDetailScreen
import com.example.ordersfire.orders.OrdersFunctions
import com.example.ordersfire.orders.OrdersRepository
import com.example.ordersfire.orders.OrdersScreen
import com.example.ordersfire.orders.OrdersViewModel
import com.example.ordersfire.photos.PhotoRepository
import com.example.ordersfire.push.TokenStore
import com.example.ordersfire.push.orderIdFromLink
import com.example.ordersfire.ui.AccountScreen
import com.example.ordersfire.ui.LoginScreen
import com.google.firebase.Firebase
import com.google.firebase.auth.auth
import com.google.firebase.firestore.firestore
import com.google.firebase.functions.functions
import com.google.firebase.storage.storage
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    /** An order opened from a notification tap (session 39), waiting to be shown. */
    private val openedFromPush = MutableStateFlow<String?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        val carts = FirestoreCartStore(Firebase.firestore)
        val auth = AuthRepository(Firebase.auth, carts, lifecycleScope)
        val orders = OrdersRepository(Firebase.firestore)
        val photos = PhotoRepository(Firebase.storage, Firebase.firestore)
        val functions = OrdersFunctions.firebase(Firebase.functions(REGION))
        val tokens = TokenStore(Firebase.firestore)
        val flags = RemoteConfigFlags(Firebase.remoteConfig, lifecycleScope) // session 41
        val analytics = FirebaseAnalyticsTracker()
        lifecycleScope.launch { auth.ensureGuest() } // guests first
        handle(intent)

        setContent {
            MaterialTheme {
                Surface(Modifier.safeDrawingPadding()) {
                    val user by auth.user.collectAsStateWithLifecycle()
                    var route by rememberSaveable(stateSaver = RouteSaver) { mutableStateOf<Route>(Route.Home) }
                    val pushed by openedFromPush.collectAsStateWithLifecycle()
                    LaunchedEffect(pushed) {
                        pushed?.let { route = Route.Order(it); openedFromPush.value = null }
                    }
                    when (val shown = guard(route, user)) {
                        Route.Home -> Column {
                            if (user?.isAnonymous == false) {
                                CheckoutEntry(viewModel { CheckoutEntryViewModel(flags) }, functions, analytics)
                            }
                            OrdersScreen(
                                vm = viewModel { OrdersViewModel(orders, auth.user) },
                                onSignIn = { route = Route.Login() },
                                onAccount = { route = Route.Account },
                                onOpen = { route = Route.Order(it) },
                            )
                        }
                        is Route.Order -> {
                            val assistantOn by flags.assistantEnabled.collectAsStateWithLifecycle()
                            OrderDetailScreen(
                                orders, photos, functions, tokens, shown.id, onBack = { route = Route.Home },
                                assistant = if (assistantOn) {
                                    OrderAssistant(GeminiAssistantModel(flags.assistantModel), CrashlyticsReporter())
                                } else null,
                            )
                        }
                        is Route.Login -> LoginScreen(auth, this@MainActivity,
                            onDone = { route = shown.from ?: Route.Home })
                        Route.Account -> AccountScreen(user, auth, tokens, onNavigate = { route = it })
                    }
                }
            }
        }
    }

    /** singleTop: a tap while the app is open arrives here instead of a new activity. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handle(intent)
    }

    private fun handle(intent: Intent?) {
        orderIdFromLink(intent?.data?.toString())?.let { openedFromPush.value = it }
    }
}
