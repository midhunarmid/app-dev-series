package com.example.orders.ui.orders

import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import com.example.orders.model.Order

/*
 * Session 11 exercise: build an order history screen.
 *
 * 1. Write OrderRow(order, modifier): a badge on the left, title and date in the
 *    middle (use Modifier.weight(1f) so long titles truncate), price on the right.
 * 2. Build OrderList(orders): a LazyColumn with a header item and items keyed by order.id.
 * 3. Wrap it in a Scaffold with a TopAppBar and a FloatingActionButton.
 *    Apply the Scaffold's inner padding!
 * 4. Add three @Preview functions: light, dark (uiMode), and fontScale = 1.8f.
 * 5. Fix what breaks: order 1004 has a very long title. What should an empty list show?
 *
 * The model (Order, Money, sampleOrders) and the theme (AppTheme) are already written.
 */

@Composable
fun OrdersScreen(orders: List<Order>, onNewOrder: () -> Unit = {}) {
    // TODO: replace this with a Scaffold and your OrderList
    Text("${orders.size} orders. Build the screen here.")
}
