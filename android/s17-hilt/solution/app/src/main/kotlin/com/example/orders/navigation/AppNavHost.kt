package com.example.orders.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navDeepLink
import com.example.orders.ui.detail.OrderDetailRoute
import com.example.orders.ui.orders.OrdersRoute
import com.example.orders.ui.search.SearchRoute

/**
 * Only the NavHost knows the NavController. Screens get lambdas
 * (session 13, "Pass events up, not the NavController down").
 */
@Composable
fun AppNavHost(nav: NavHostController = rememberNavController()) {
    NavHost(nav, startDestination = Orders) {
        composable<Orders> {
            OrdersRoute(
                onOpen = { id -> nav.navigate(OrderDetail(id)) { launchSingleTop = true } },
                onSearch = { nav.navigate(Search) { launchSingleTop = true } },
            )
        }
        composable<Search> {
            SearchRoute(onOpen = { id -> nav.navigate(OrderDetail(id)) }, onBack = { nav.popBackStack() })
        }
        composable<OrderDetail>(
            // https://shop.example.com/order/1002 opens OrderDetail("1002").
            // Launched from outside, Navigation builds Orders -> OrderDetail, so Back goes up.
            deepLinks = listOf(navDeepLink<OrderDetail>(basePath = DEEP_LINK_BASE)),
        ) {
            OrderDetailRoute(onBack = { nav.popBackStack() })
        }
    }
}
