import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Session 26: the iOS side of the same contract (method name, error codes, percent units).
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BatteryBridge") else { return }
    let channel = FlutterMethodChannel(
      name: "com.example.battery_bridge/battery",
      binaryMessenger: registrar.messenger())

    channel.setMethodCallHandler { call, result in
      guard call.method == "getLevel" else {
        return result(FlutterMethodNotImplemented)
      }
      UIDevice.current.isBatteryMonitoringEnabled = true
      let level = UIDevice.current.batteryLevel  // 0.0 to 1.0, or -1 (simulator)
      if level < 0 {
        result(FlutterError(code: "UNAVAILABLE", message: "Battery level not available", details: nil))
      } else {
        result(Int(level * 100))  // same units as Android: a percentage
      }
    }
    // The charging EventChannel is left as an exercise on iOS:
    // observe UIDevice.batteryStateDidChangeNotification in a FlutterStreamHandler.
  }
}
