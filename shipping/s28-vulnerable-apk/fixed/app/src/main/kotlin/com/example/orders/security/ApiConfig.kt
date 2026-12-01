package com.example.orders.security

import com.example.orders.BuildConfig

/**
 * FIX 1: no secrets in the app. The base URL comes from the build (HTTPS only), and the
 * API key lives on YOUR server, which calls the third-party API on the user's behalf.
 * Anything shipped in an APK should be treated as public.
 */
object ApiConfig {
    val BASE_URL: String = BuildConfig.BASE_URL
}