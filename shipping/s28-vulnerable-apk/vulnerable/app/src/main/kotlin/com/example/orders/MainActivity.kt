package com.example.orders

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.example.orders.model.sampleOrders
import com.example.orders.security.Session
import com.example.orders.ui.orders.OrdersScreen
import com.example.orders.ui.theme.AppTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        // Pretend sign-in. The server said "not premium", but that answer is stored and trusted locally.
        Session(this).save(token = "eyJhbGciOiJIUzI1NiJ9.demo.token", isPremium = false)
        setContent {
            AppTheme { OrdersScreen(orders = sampleOrders) }
        }
    }
}
