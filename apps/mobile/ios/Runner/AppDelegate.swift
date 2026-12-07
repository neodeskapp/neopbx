import AVFoundation
import AuthenticationServices
import Flutter
import UIKit
import UserNotifications

/// Shared flag read by SceneDelegate to cover app content in the app switcher
/// while app lock is enabled.
final class AppSecurityState {
  static let shared = AppSecurityState()
  var enabled = false
}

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
    // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BrowserSignIn") {
      BrowserSignIn.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AppPermissionsPlugin") {
      AppPermissionsPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AppSecurityPlugin") {
      AppSecurityPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DiagnosticsPlugin") {
      DiagnosticsPlugin.register(with: registrar)
    }
  }
}

/// The channel org.neopbx.app/browser_sign_in: opens an identity provider's
/// sign-in in ASWebAuthenticationSession and answers the address the page
/// sent the browser back to, or nil when the person closed it.
class BrowserSignIn: NSObject, FlutterPlugin, ASWebAuthenticationPresentationContextProviding {
  private var session: ASWebAuthenticationSession?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/browser_sign_in", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(BrowserSignIn(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "authenticate",
          let args = call.arguments as? [String: Any],
          let urlString = args["url"] as? String,
          let url = URL(string: urlString),
          let scheme = args["callbackScheme"] as? String
    else {
      result(FlutterMethodNotImplemented)
      return
    }
    session?.cancel()
    let session = ASWebAuthenticationSession(url: url, callbackURLScheme: scheme) { callback, error in
      if let callback = callback {
        result(callback.absoluteString)
      } else if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
        result(nil)
      } else {
        result(FlutterError(code: "browser_failed", message: error?.localizedDescription, details: nil))
      }
    }
    // No shared cookies with Safari: each sign-in starts clean.
    session.prefersEphemeralWebBrowserSession = true
    session.presentationContextProvider = self
    self.session = session
    session.start()
  }

  func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    return scenes.flatMap { $0.windows }.first { $0.isKeyWindow } ?? ASPresentationAnchor()
  }
}

/// The channel org.neopbx.app/permissions: checks and asks for microphone and
/// notification permissions and opens iOS Settings for NeoPBX.
class AppPermissionsPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/permissions", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(AppPermissionsPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "microphoneStatus":
      result(Self.mapMic(AVAudioSession.sharedInstance().recordPermission))
    case "requestMicrophone":
      AVAudioSession.sharedInstance().requestRecordPermission { granted in
        DispatchQueue.main.async {
          result(granted ? "granted" : "denied")
        }
      }
    case "notificationsStatus":
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        DispatchQueue.main.async {
          result(Self.mapNotification(settings.authorizationStatus))
        }
      }
    case "requestNotifications":
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
        DispatchQueue.main.async {
          result(granted ? "granted" : "denied")
        }
      }
    case "openAppSettings":
      guard let url = URL(string: UIApplication.openSettingsURLString) else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func mapMic(_ permission: AVAudioSession.RecordPermission) -> String {
    switch permission {
    case .granted:
      return "granted"
    case .denied:
      return "denied"
    case .undetermined:
      return "notDetermined"
    @unknown default:
      return "notDetermined"
    }
  }

  private static func mapNotification(_ status: UNAuthorizationStatus) -> String {
    switch status {
    case .authorized, .provisional, .ephemeral:
      return "granted"
    case .denied:
      return "denied"
    case .notDetermined:
      return "notDetermined"
    @unknown default:
      return "notDetermined"
    }
  }
}

/// The channel org.neopbx.app/app_security: records whether the app switcher
/// privacy cover is active and reports monotonic uptime including device sleep.
class AppSecurityPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/app_security", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(AppSecurityPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "setScreenProtection":
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      AppSecurityState.shared.enabled = (args["enabled"] as? Bool) ?? false
      result(nil)
    case "elapsedRealtimeMs":
      // On Darwin, CLOCK_MONOTONIC is backed by mach_continuous_time and keeps
      // advancing while the device sleeps, unlike system wall time.
      result(Int64(clock_gettime_nsec_np(CLOCK_MONOTONIC) / 1_000_000))
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

/// The channel org.neopbx.app/diagnostics: writes a redacted text file to the
/// temporary folder and presents iOS's share sheet.
class DiagnosticsPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/diagnostics", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(DiagnosticsPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "export",
          let args = call.arguments as? [String: Any],
          let content = args["content"] as? String
    else {
      result(FlutterMethodNotImplemented)
      return
    }
    let rawName = (args["filename"] as? String) ?? "neopbx-diagnostics.txt"
    let safeName = rawName.replacingOccurrences(of: "[^A-Za-z0-9._-]", with: "_", options: .regularExpression)
    let tempDir = FileManager.default.temporaryDirectory
    if let items = try? FileManager.default.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: nil) {
      for item in items where item.lastPathComponent.hasPrefix("neopbx-diagnostics") {
        try? FileManager.default.removeItem(at: item)
      }
    }
    let url = tempDir.appendingPathComponent(safeName)
    do {
      try content.write(to: url, atomically: true, encoding: .utf8)
      DispatchQueue.main.async {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let root = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }?.rootViewController
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let popover = activity.popoverPresentationController, let view = root?.view {
          popover.sourceView = view
          popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        root?.present(activity, animated: true)
        result(url.path)
      }
    } catch {
      result(FlutterError(code: "export_failed", message: error.localizedDescription, details: nil))
    }
  }
}
