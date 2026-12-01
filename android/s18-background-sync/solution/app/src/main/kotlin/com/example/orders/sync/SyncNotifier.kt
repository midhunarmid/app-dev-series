package com.example.orders.sync

import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.net.toUri
import com.example.orders.navigation.DEEP_LINK_BASE
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject

/** One channel per kind of notification; sync problems are LOW importance (session 18). */
class SyncNotifier @Inject constructor(
    @ApplicationContext private val context: Context,
) {
    private val manager = NotificationManagerCompat.from(context)

    fun createChannels() {
        manager.createNotificationChannelsCompat(
            listOf(
                NotificationChannelCompat.Builder(CHANNEL_SYNC, NotificationManagerCompat.IMPORTANCE_LOW)
                    .setName("Sync problems")
                    .setDescription("Changes that couldn't be saved to your account")
                    .build(),
            ),
        )
    }

    @SuppressLint("MissingPermission") // checked with areNotificationsEnabled()
    fun notifyRejected(orderIds: List<String>) {
        if (!manager.areNotificationsEnabled() || orderIds.isEmpty()) return
        val first = orderIds.first()
        // The tap opens the same deep link as the email (session 13): one tested path.
        val open = PendingIntent.getActivity(
            context, first.hashCode(),
            Intent(Intent.ACTION_VIEW, "$DEEP_LINK_BASE/$first".toUri()).setPackage(context.packageName),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notification = NotificationCompat.Builder(context, CHANNEL_SYNC)
            .setSmallIcon(android.R.drawable.stat_notify_error)
            .setContentTitle("Couldn't save a change")
            .setContentText("Your favourite on order $first was undone.")
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        manager.notify(NOTIFICATION_ID, notification) // stable id: updates, never stacks
    }

    companion object {
        const val CHANNEL_SYNC = "sync"
        private const val NOTIFICATION_ID = 1801
    }
}
