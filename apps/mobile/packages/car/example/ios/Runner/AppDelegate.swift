import Flutter
import UIKit
import neopbx_car

#if NEOPBX_CARPLAY_ENABLED
import Intents
import neopbx_car_carplay
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    #if NEOPBX_CARPLAY_ENABLED
    NeoPbxCarPlayIntegration.install()
    #endif
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  #if NEOPBX_CARPLAY_ENABLED
  override func application(_ application: UIApplication, handlerFor intent: INIntent) -> Any? {
    if let handler = NeoPbxCarPlayIntegration.handler(for: intent) {
      return handler
    }
    return super.application(application, handlerFor: intent)
  }

  override func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
  ) -> Bool {
    if NeoPbxCarPlayIntegration.handleUserActivity(userActivity) {
      return true
    }
    return super.application(
      application,
      continue: userActivity,
      restorationHandler: restorationHandler
    )
  }
  #endif
}
