package com.example.ordersfire.push

import com.google.firebase.Firebase
import com.google.firebase.auth.auth
import com.google.firebase.firestore.firestore
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** Receives foreground notification messages and all data messages (session 39). */
class OrdersMessagingService : FirebaseMessagingService() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    /** May run before anyone signs in; then the next registerDevice saves it. */
    override fun onNewToken(token: String) {
        val uid = Firebase.auth.currentUser?.uid ?: return
        scope.launch { runCatching { TokenStore(Firebase.firestore).save(uid, token) } }
    }

    /** The warm-up: in the foreground, nothing shows unless we show it. */
    override fun onMessageReceived(message: RemoteMessage) {
        val link = message.data["link"] ?: return
        OrderNotifier(this).show(
            title = message.notification?.title ?: "Order update",
            body = message.notification?.body.orEmpty(),
            link = link,
        )
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
