package com.example.orders

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.example.orders.navigation.AppNavHost
import com.example.orders.ui.theme.AppTheme

/** A single Activity hosts every screen (session 13, "One activity"). */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            AppTheme { AppNavHost() }
        }
    }
}
