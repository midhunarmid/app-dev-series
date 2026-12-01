package com.example.orders

import android.app.Application
import dagger.hilt.android.HiltAndroidApp

/** Generates the root of the dependency graph (session 17, "Setup"). */
@HiltAndroidApp
class OrdersApp : Application()