package com.example.ordersfire.orders

import android.Manifest
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts.RequestPermission
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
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
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.ordersfire.assistant.AskAboutOrder
import com.example.ordersfire.assistant.OrderAssistant
import com.example.ordersfire.photos.PhotoRepository
import com.example.ordersfire.photos.PhotoStrip
import com.example.ordersfire.push.TokenStore
import kotlinx.coroutines.launch

@Composable
fun OrderDetailScreen(
    repo: OrdersRepository,
    photos: PhotoRepository,
    functions: OrdersFunctions,
    tokens: TokenStore,
    orderId: String,
    onBack: () -> Unit,
    assistant: OrderAssistant? = null, // null while the assistant_enabled flag is off
) {
    val scope = rememberCoroutineScope()
    var message by remember { mutableStateOf<String?>(null) }
    val order by remember(orderId) { repo.watchOne(orderId) }.collectAsStateWithLifecycle(null)
    var note by remember(order?.note) { mutableStateOf(order?.note.orEmpty()) }

    // Ask for notification permission in context (session 39), then save the token.
    val askToNotify = rememberLauncherForActivityResult(RequestPermission()) { granted ->
        val uid = order?.ownerId
        if (granted && uid != null) scope.launch { tokens.registerDevice(uid); message = "We’ll let you know." }
        else message = "Notifications are off."
    }

    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        TextButton(onClick = onBack) { Text("Back") }
        val o = order ?: return@Column Text("Loading…")
        Text(o.number, style = MaterialTheme.typography.headlineSmall)
        Text(if (o.syncing) "Waiting to sync" else labelFor(o.status))
        o.items.forEach { Text("${it.qty} × ${it.name}  ${formatMoney(it.lineMinor, o.currency)}") }
        Text("Total ${formatMoney(o.totalMinor, o.currency)}")
        PhotoStrip(o, photos)
        assistant?.let { AskAboutOrder(o, it) }
        if (o.status == OrderStatus.PLACED || o.status == OrderStatus.ON_HOLD) {
            TextButton(onClick = {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    askToNotify.launch(Manifest.permission.POST_NOTIFICATIONS)
                } else {
                    scope.launch { tokens.registerDevice(o.ownerId); message = "We’ll let you know." }
                }
            }) { Text("Tell me when it ships") }
            TextButton(onClick = { scope.launch { message = describeCancel(functions.cancel(o.id)) } }) {
                Text("Cancel order")
            }
        }
        message?.let { Text(it) }
        OutlinedTextField(note, { note = it.take(500) }, label = { Text("Delivery note") })
        TextButton(onClick = { repo.updateNote(o.id, note) }) { Text("Save note") }
    }
}
