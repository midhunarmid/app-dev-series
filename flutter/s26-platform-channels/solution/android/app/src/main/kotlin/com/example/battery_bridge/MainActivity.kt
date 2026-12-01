package com.example.battery_bridge

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/** Session 26: the Android side of the bridge. Channel names must match lib/battery.dart. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "com.example.battery_bridge/battery")
            .setMethodCallHandler { call, result ->
                // Reply exactly once: success, error or notImplemented.
                if (call.method != "getLevel") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val bm = getSystemService(BATTERY_SERVICE) as BatteryManager
                val level = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                if (level >= 0) result.success(level)
                else result.error("UNAVAILABLE", "Battery level not available", null)
            }

        EventChannel(messenger, "com.example.battery_bridge/charging")
            .setStreamHandler(ChargingHandler(applicationContext))
    }
}

/** onListen starts the native listener; onCancel ALWAYS cleans it up. */
class ChargingHandler(private val context: Context) : EventChannel.StreamHandler {
    private var receiver: BroadcastReceiver? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        receiver = object : BroadcastReceiver() {
            override fun onReceive(c: Context, intent: Intent) {
                val status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, -1)
                // Broadcasts arrive on the main thread, which is where the sink must be called.
                events.success(
                    status == BatteryManager.BATTERY_STATUS_CHARGING ||
                        status == BatteryManager.BATTERY_STATUS_FULL,
                )
            }
        }
        context.registerReceiver(receiver, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
    }

    override fun onCancel(arguments: Any?) {
        receiver?.let(context::unregisterReceiver)
        receiver = null
    }
}
