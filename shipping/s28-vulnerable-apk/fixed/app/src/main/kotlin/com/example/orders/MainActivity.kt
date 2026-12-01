package com.example.orders

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.example.orders.model.sampleOrders
import com.example.orders.security.InMemoryTokenStore
import com.example.orders.security.Session
import com.example.orders.ui.orders.OrdersScreen
import com.example.orders.ui.theme.AppTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        // Pretend sign-in. Only the token is kept; premium is asked of the server when needed.
        Session(InMemoryTokenStore()).save(token = "eyJhbGciOiJIUzI1NiJ9.demo.token")
        setContent {
            AppTheme { OrdersScreen(orders = sampleOrders) }
        }
    }
}
