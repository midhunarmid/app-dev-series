package com.example.ordersfire

import androidx.compose.runtime.saveable.Saver
import com.example.ordersfire.nav.Route

/** Keep the current screen across rotation and process death. */
val RouteSaver = Saver<Route, String>(
    save = { when (it) { is Route.Account -> "account"; is Route.Order -> "order:${it.id}"; else -> "home" } },
    restore = {
        when {
            it == "account" -> Route.Account
            it.startsWith("order:") -> Route.Order(it.removePrefix("order:"))
            else -> Route.Home
        }
    },
)