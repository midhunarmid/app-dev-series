package com.example.orders

import android.app.Application
import com.example.orders.data.AppGraph

/** Runs before any Activity. Keep it light: everything in AppGraph is created lazily. */
class OrdersApp : Application() {
    override fun onCreate() {
        super.onCreate()
        AppGraph.init(this)
    }
}
