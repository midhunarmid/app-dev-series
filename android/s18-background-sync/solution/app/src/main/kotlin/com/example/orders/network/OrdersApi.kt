package com.example.orders.network

import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Response
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory
import retrofit2.create
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.Header
import retrofit2.http.POST
import retrofit2.http.Path
import retrofit2.http.Query
import java.util.concurrent.TimeUnit

/** The API as a Kotlin interface (session 15, "Retrofit"). Suspend functions are main-safe. */
interface OrdersApi {
    @GET("v1/orders")
    suspend fun orders(@Query("page") page: Int = 1, @Query("q") query: String? = null): PageDto<OrderDto>

    @GET("v1/orders/{id}")
    suspend fun order(@Path("id") id: String): OrderDto

    @POST("v1/orders/{id}/favourite")
    suspend fun setFavourite(
        @Path("id") id: String,
        @Body body: FavouriteDto,
        // Session 16/18: the outbox entry id, so a retried request is never applied twice.
        @Header("Idempotency-Key") idempotencyKey: String? = null,
    ): Response<Unit>

    @POST("v1/orders/{id}/cancel")
    suspend fun cancel(@Path("id") id: String): Response<Unit>
}

/** Adds headers every request needs, in one place (session 15, "Interceptors"). */
class AppHeadersInterceptor(private val appVersion: String) : okhttp3.Interceptor {
    override fun intercept(chain: okhttp3.Interceptor.Chain): okhttp3.Response =
        chain.proceed(
            chain.request().newBuilder()
                .header("X-App-Version", appVersion)
                .build(),
        )
}

/** One OkHttpClient and one Retrofit for the whole app. */
fun buildOrdersApi(baseUrl: String, appVersion: String, debug: Boolean): OrdersApi {
    val okHttp = OkHttpClient.Builder()
        .addInterceptor(AppHeadersInterceptor(appVersion))
        .apply {
            if (debug) {
                addInterceptor(
                    HttpLoggingInterceptor().apply {
                        level = HttpLoggingInterceptor.Level.BODY
                        redactHeader("Authorization")
                    },
                )
            }
        }
        .callTimeout(30, TimeUnit.SECONDS) // the whole call, not just silence between bytes
        .build()

    return Retrofit.Builder()
        .baseUrl(baseUrl)
        .client(okHttp)
        .addConverterFactory(AppJson.asConverterFactory("application/json".toMediaType()))
        .build()
        .create()
}
