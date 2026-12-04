package com.example.ordersfire.nav

import com.example.ordersfire.auth.SessionUser

sealed interface Route {
    data object Home : Route
    data class Login(val from: Route? = null) : Route
    data object Account : Route
    data class Order(val id: String) : Route
}

/** The login guard (sessions 23 and 33): guests shop, but the account needs a real one. */
fun guard(route: Route, user: SessionUser?): Route {
    val signedIn = user != null && !user.isAnonymous
    return if (route is Route.Account && !signedIn) Route.Login(from = route) else route
}