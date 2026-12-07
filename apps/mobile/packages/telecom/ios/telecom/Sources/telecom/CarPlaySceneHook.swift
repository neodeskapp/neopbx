import Foundation

/// CarPlay integration point for the phone app.
///
/// Active call screens, incoming call alerts, steering-wheel controls (answer, end, mute, hold,
/// swap) and car audio routing (.carAudio) work through CallKit without a CarPlay entitlement.
///
/// Browsing templates (recent calls, favourites, contacts, keypad) require Apple's
/// com.apple.developer.carplay-calling entitlement and a CPTemplateApplicationSceneDelegate.
/// The mobile-car-video workstream implements this protocol behind a build setting once that
/// entitlement exists and registers it on TelecomRuntime.shared.carPlayBrowsingDelegate.
@MainActor
public protocol TelecomCarPlayBrowsingDelegate: AnyObject {
  func carPlayDidConnect()
  func carPlayDidDisconnect()
}
