package com.example.orders

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.orders.security.ApiConfig
import com.example.orders.security.Session

/** A debug screen someone forgot to remove. It's exported, so anyone can open it. */
class AdminActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val session = Session(this)
        setContent {
            Column(Modifier.padding(24.dp)) {
                Text("Admin tools")
                Text("Token: ${session.token}")
                Text("Key: ${ApiConfig.API_KEY}")
            }
        }
    }
}