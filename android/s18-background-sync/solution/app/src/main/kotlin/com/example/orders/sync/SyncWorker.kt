package com.example.orders.sync

import android.content.Context
import androidx.hilt.work.HiltWorker
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.example.orders.data.SyncRequester
import dagger.assisted.Assisted
import dagger.assisted.AssistedInject
import dagger.hilt.android.qualifiers.ApplicationContext
import java.util.concurrent.TimeUnit
import javax.inject.Inject

/**
 * Delivers the outbox. WorkManager persists the request, waits for a network,
 * retries with backoff, and survives reboots (session 18, "WorkManager").
 */
@HiltWorker
class SyncWorker @AssistedInject constructor(
    @Assisted context: Context,
    @Assisted params: WorkerParameters,
    private val flusher: OutboxFlusher,
    private val notifier: SyncNotifier,
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result = when (val r = flusher.flush()) {
        FlushResult.Done -> Result.success()
        FlushResult.Retry -> Result.retry()
        is FlushResult.Rejected -> {
            notifier.notifyRejected(r.orderIds)
            Result.success()
        }
    }

    companion object {
        const val UNIQUE_NAME = "outbox-sync"
    }
}

/** Enqueues sync as unique work: tapping ten hearts never queues ten workers. */
class WorkManagerSyncRequester @Inject constructor(
    @ApplicationContext private val context: Context,
) : SyncRequester {
    override fun requestSync() {
        val request = OneTimeWorkRequestBuilder<SyncWorker>()
            .setConstraints(Constraints(requiredNetworkType = NetworkType.CONNECTED))
            .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 30, TimeUnit.SECONDS)
            .build()
        // APPEND_OR_REPLACE: a change made while a sync runs gets its own run afterwards.
        WorkManager.getInstance(context)
            .enqueueUniqueWork(SyncWorker.UNIQUE_NAME, ExistingWorkPolicy.APPEND_OR_REPLACE, request)
    }
}
