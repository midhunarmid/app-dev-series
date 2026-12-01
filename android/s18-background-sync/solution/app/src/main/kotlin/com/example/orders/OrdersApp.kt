package com.example.orders

import android.app.Application
import androidx.hilt.work.HiltWorkerFactory
import androidx.work.Configuration
import com.example.orders.sync.SyncNotifier
import dagger.hilt.android.HiltAndroidApp
import javax.inject.Inject

/**
 * WorkManager creates workers itself, so it needs Hilt's factory to inject them
 * (session 17, "Workers and the rest"). The default initializer is removed in the manifest.
 */
@HiltAndroidApp
class OrdersApp : Application(), Configuration.Provider {
    @Inject lateinit var workerFactory: HiltWorkerFactory
    @Inject lateinit var notifier: SyncNotifier

    override val workManagerConfiguration: Configuration
        get() = Configuration.Builder().setWorkerFactory(workerFactory).build()

    override fun onCreate() {
        super.onCreate()
        notifier.createChannels() // safe to call every launch
    }
}