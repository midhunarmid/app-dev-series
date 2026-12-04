package com.example.ordersfire.assistant

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import com.example.ordersfire.orders.Order
import kotlinx.coroutines.launch

/** "Ask about this order": labelled as AI, with its source, and a support way out. */
@Composable
fun AskAboutOrder(order: Order, assistant: OrderAssistant) {
    var question by remember { mutableStateOf("Where is my order?") }
    var reply by remember { mutableStateOf<AssistantReply?>(null) }
    var busy by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    Column {
        OutlinedTextField(question, { question = it.take(200) }, label = { Text("Ask about this order") })
        TextButton(enabled = !busy, onClick = {
            busy = true
            scope.launch { reply = assistant.ask(order, question); busy = false }
        }) { Text("Ask") }
        reply?.let {
            Text(it.answer)
            Text("AI-generated, based on order ${order.number}.", style = MaterialTheme.typography.bodySmall)
            if (it.needsSupport) TextButton(onClick = {}) { Text("Contact support") }
        }
    }
}
