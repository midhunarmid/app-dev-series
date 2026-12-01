package com.example.battery_bridge

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Session 26 exercise: the Android side of the bridge.
 *
 * TODO(4): in configureFlutterEngine, create a MethodChannel named
 *          "com.example.battery_bridge/battery" on flutterEngine.dartExecutor.binaryMessenger.
 *          For "getLevel", read BatteryManager.BATTERY_PROPERTY_CAPACITY and reply exactly once:
 *          result.success(level), result.error("UNAVAILABLE", ...), or result.notImplemented().
 * TODO(5): an EventChannel "com.example.battery_bridge/charging" with a StreamHandler that
 *          registers a BroadcastReceiver for ACTION_BATTERY_CHANGED in onListen and
 *          ALWAYS unregisters it in onCancel.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
    }
}