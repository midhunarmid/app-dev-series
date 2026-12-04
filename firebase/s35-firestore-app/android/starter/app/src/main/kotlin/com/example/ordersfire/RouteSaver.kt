package com.example.ordersfire

import androidx.compose.runtime.saveable.Saver
import com.example.ordersfire.nav.Route

/** Keep the current screen across rotation and process death. */
val RouteSaver = Saver<Route, String>(
    save = { if (it is Route.Account) "account" else "home" },
    restore = { if (it == "account") Route.Account else Route.Home },
)