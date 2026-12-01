package com.example.orders.data

import android.content.Context
import androidx.room.Room
import com.example.orders.BuildConfig
import com.example.orders.db.AppDatabase
import com.example.orders.model.Order
import com.example.orders.model.sampleOrders
import com.example.orders.network.FavouriteDto
import com.example.orders.network.NetResult
import com.example.orders.network.OrdersApi
import com.example.orders.network.buildOrdersApi
import com.example.orders.network.safeCall
import com.example.orders.network.safeResponse
import com.example.orders.network.toDomain
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.update

/** What a refresh means to the app. The ViewModel never sees an HTTP status. */
sealed interface RefreshResult {
    data object Done : RefreshResult
    data object Offline : RefreshResult
    data object Failed : RefreshResult
}

/** Domain outcomes: "409" means nothing to the UI, "AlreadyShipped" does. */
enum class CancelOutcome { Cancelled, AlreadyShipped, TryAgainOnline, Failed }

interface OrdersRepository {
    fun orders(): Flow<List<Order>>
    fun order(id: String): Flow<Order?>
    fun favourites(): Flow<Set<String>>
    suspend fun toggleFavourite(id: String)
    suspend fun refresh(): RefreshResult
    suspend fun cancel(id: String): CancelOutcome
}

/**
 * Session 15: orders come from the API. The result is kept in memory for the screens;
 * session 16 replaces that cache with a Room database (offline-first).
 */
class NetworkOrdersRepository(private val api: OrdersApi) : OrdersRepository {
    private val cache = MutableStateFlow<List<Order>?>(null)
    private val favs = MutableStateFlow<Set<String>>(emptySet())

    override fun orders(): Flow<List<Order>> = cache.filterNotNull()
    override fun order(id: String): Flow<Order?> = cache.filterNotNull().map { list -> list.firstOrNull { it.id == id } }
    override fun favourites(): Flow<Set<String>> = favs.asStateFlow()

    override suspend fun refresh(): RefreshResult = when (val r = safeCall { api.orders(page = 1) }) {
        is NetResult.Ok -> {
            cache.value = r.value.items.mapNotNull { it.toDomain() } // bad orders are dropped, not crashed on
            favs.value = r.value.items.filter { it.isFavourite }.map { it.id }.toSet()
            RefreshResult.Done
        }
        NetResult.Offline -> RefreshResult.Offline
        else -> RefreshResult.Failed
    }

    override suspend fun toggleFavourite(id: String) {
        val nowFavourite = id !in favs.value
        favs.update { if (nowFavourite) it + id else it - id } // optimistic
        val r = safeResponse { api.setFavourite(id, FavouriteDto(nowFavourite)) }
        if (r !is NetResult.Ok) favs.update { if (nowFavourite) it - id else it + id } // roll back
    }

    override suspend fun cancel(id: String): CancelOutcome = when (val r = safeResponse { api.cancel(id) }) {
        is NetResult.Ok -> CancelOutcome.Cancelled.also { refresh() }
        NetResult.Offline -> CancelOutcome.TryAgainOnline
        is NetResult.Http -> if (r.code == 409) CancelOutcome.AlreadyShipped else CancelOutcome.Failed
        is NetResult.Unexpected -> CancelOutcome.Failed
    }
}

/** Still useful for previews and tests that don't care about the network. */
class InMemoryOrdersRepository(private val all: List<Order> = sampleOrders) : OrdersRepository {
    private val favs = MutableStateFlow<Set<String>>(emptySet())
    override fun orders(): Flow<List<Order>> = flowOf(all)
    override fun order(id: String): Flow<Order?> = flowOf(all.firstOrNull { it.id == id })
    override fun favourites(): StateFlow<Set<String>> = favs.asStateFlow()
    override suspend fun toggleFavourite(id: String) = favs.update { if (id in it) it - id else it + id }
    override suspend fun refresh(): RefreshResult = RefreshResult.Done
    override suspend fun cancel(id: String): CancelOutcome = CancelOutcome.Cancelled
}

/** Hand-written container (session 5). Session 17 replaces it with Hilt. */
object AppGraph {
    private lateinit var appContext: Context

    /** Called once from OrdersApp.onCreate. Only the Application context: never an Activity. */
    fun init(context: Context) {
        appContext = context.applicationContext
    }

    private val api: OrdersApi by lazy {
        buildOrdersApi(BuildConfig.API_URL, BuildConfig.VERSION_NAME, debug = BuildConfig.DEBUG)
    }
    private val db: AppDatabase by lazy {
        Room.databaseBuilder(appContext, AppDatabase::class.java, "orders.db").build()
    }
    val ordersRepository: OrdersRepository by lazy { OfflineFirstOrdersRepository(db.orders(), api) }
    val isOnline: Flow<Boolean> by lazy { appContext.isOnline() }
    val searchRepository: SearchRepository by lazy { NetworkSearchRepository(api) }
}
