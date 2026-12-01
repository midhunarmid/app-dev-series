package com.example.orders.di

import android.content.Context
import androidx.room.Room
import com.example.orders.BuildConfig
import com.example.orders.data.NetworkSearchRepository
import com.example.orders.data.OfflineFirstOrdersRepository
import com.example.orders.data.OrdersRepository
import com.example.orders.data.SearchRepository
import com.example.orders.data.SyncRequester
import com.example.orders.sync.WorkManagerSyncRequester
import com.example.orders.data.isOnline
import com.example.orders.db.AppDatabase
import com.example.orders.db.OrderDao
import com.example.orders.network.OrdersApi
import com.example.orders.network.buildOrdersApi
import dagger.Binds
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import kotlinx.coroutines.flow.Flow
import javax.inject.Qualifier
import javax.inject.Singleton

/** Two things of the same type need a qualifier (session 17, "Qualifiers"). */
@Qualifier @Retention(AnnotationRetention.BINARY) annotation class IsOnline

/** @Provides: for things we can't annotate ourselves (session 17, "@Provides"). */
@Module
@InstallIn(SingletonComponent::class)
object NetworkModule {
    @Provides @Singleton
    fun ordersApi(): OrdersApi =
        buildOrdersApi(BuildConfig.API_URL, BuildConfig.VERSION_NAME, debug = BuildConfig.DEBUG)
}

@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {
    // Singleton because building a database is expensive and it must be shared.
    @Provides @Singleton
    fun database(@ApplicationContext context: Context): AppDatabase =
        Room.databaseBuilder(context, AppDatabase::class.java, "orders.db").build()

    @Provides fun orderDao(db: AppDatabase): OrderDao = db.orders()

    // Application context only: a singleton must never hold an Activity.
    @Provides @IsOnline
    fun isOnline(@ApplicationContext context: Context): Flow<Boolean> = context.isOnline()
}

/** @Binds: "when someone asks for the interface, give them this" (session 17, "@Binds"). */
@Module
@InstallIn(SingletonComponent::class)
abstract class DataModule {
    @Binds @Singleton
    abstract fun orders(impl: OfflineFirstOrdersRepository): OrdersRepository

    @Binds
    abstract fun search(impl: NetworkSearchRepository): SearchRepository

    @Binds
    abstract fun syncRequester(impl: WorkManagerSyncRequester): SyncRequester
}
