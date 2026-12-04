package com.example.ordersfire

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.ui.Modifier
import com.example.ordersfire.hello.HelloRepository
import com.example.ordersfire.hello.HelloScreen
import com.google.firebase.Firebase
import com.google.firebase.firestore.firestore

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        val repo = HelloRepository(Firebase.firestore)
        setContent {
            MaterialTheme {
                Surface { HelloScreen(repo, Modifier.safeDrawingPadding()) }
            }
        }
    }
}