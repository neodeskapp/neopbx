import AuthenticationServices
import AVFoundation
import Contacts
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
    // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BrowserSignIn") {
      BrowserSignIn.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeviceContacts") {
      DeviceContactsPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RecordingAudio") {
      RecordingAudioPlugin.register(with: registrar)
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

/// The channel org.neopbx.app/contacts: reads the phone's own address book
/// with permission (never uploaded) and saves a contact when asked.
class DeviceContactsPlugin: NSObject, FlutterPlugin {
  private let store = CNContactStore()

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/contacts", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(DeviceContactsPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "permissionStatus":
      result(statusString(CNContactStore.authorizationStatus(for: .contacts)))
    case "requestPermission":
      store.requestAccess(for: .contacts) { granted, _ in
        DispatchQueue.main.async {
          if granted {
            result("granted")
          } else {
            result(self.statusString(CNContactStore.authorizationStatus(for: .contacts)))
          }
        }
      }
    case "readAll":
      readAll(result: result)
    case "addContact":
      guard let args = call.arguments as? [String: Any],
            let number = (args["number"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
            !number.isEmpty
      else {
        result(FlutterError(code: "bad_arguments", message: "number is needed", details: nil))
        return
      }
      let name = (args["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      addContact(name: name, number: number, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func statusString(_ status: CNAuthorizationStatus) -> String {
    switch status {
    case .authorized:
      return "granted"
    case .notDetermined:
      return "unknown"
    case .denied, .restricted:
      return "permanently_denied"
    @unknown default:
      // CNAuthorizationStatus.limited (rawValue 4 on iOS 18+) grants read
      // access to the contacts the person selected; anything else fails closed.
      return status.rawValue == 4 ? "granted" : "denied"
    }
  }

  private func readAll(result: @escaping FlutterResult) {
    let status = CNContactStore.authorizationStatus(for: .contacts)
    guard statusString(status) == "granted" else {
      result([])
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let keys: [CNKeyDescriptor] = [
        CNContactIdentifierKey as CNKeyDescriptor,
        CNContactGivenNameKey as CNKeyDescriptor,
        CNContactFamilyNameKey as CNKeyDescriptor,
        CNContactOrganizationNameKey as CNKeyDescriptor,
        CNContactPhoneNumbersKey as CNKeyDescriptor,
        CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
      ]
      let request = CNContactFetchRequest(keysToFetch: keys)
      var list: [[String: Any]] = []
      do {
        try self.store.enumerateContacts(with: request) { contact, _ in
          guard !contact.phoneNumbers.isEmpty else { return }
          let formatted = CNContactFormatter.string(from: contact, style: .fullName)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
          let name = formatted.isEmpty ? contact.organizationName.trimmingCharacters(in: .whitespacesAndNewlines) : formatted
          guard !name.isEmpty else { return }
          let numbers: [[String: String]] = contact.phoneNumbers.compactMap { entry in
            let raw = entry.value.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !raw.isEmpty else { return nil }
            let label = entry.label.map { CNLabeledValue<NSString>.localizedString(forLabel: $0) } ?? ""
            return ["number": raw, "label": label]
          }
          if !numbers.isEmpty {
            list.append(["id": contact.identifier, "name": name, "numbers": numbers])
          }
        }
        DispatchQueue.main.async { result(list) }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "read_failed", message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  private func addContact(name: String, number: String, result: @escaping FlutterResult) {
    let saveBlock: () -> Void = {
      DispatchQueue.global(qos: .userInitiated).async {
        let contact = CNMutableContact()
        let parts = name.split(separator: " ", maxSplits: 1).map(String.init)
        if parts.count == 2 {
          contact.givenName = parts[0]
          contact.familyName = parts[1]
        } else if parts.count == 1 {
          contact.givenName = parts[0]
        }
        contact.phoneNumbers = [
          CNLabeledValue(label: CNLabelPhoneNumberMain, value: CNPhoneNumber(stringValue: number))
        ]
        let req = CNSaveRequest()
        req.add(contact, toContainerWithIdentifier: nil)
        do {
          try self.store.execute(req)
          DispatchQueue.main.async { result(true) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(code: "add_failed", message: error.localizedDescription, details: nil))
          }
        }
      }
    }
    let status = CNContactStore.authorizationStatus(for: .contacts)
    if statusString(status) == "granted" {
      saveBlock()
    } else if status == .notDetermined {
      store.requestAccess(for: .contacts) { granted, _ in
        if granted {
          saveBlock()
        } else {
          DispatchQueue.main.async { result(false) }
        }
      }
    } else {
      result(false)
    }
  }
}

/// The channel org.neopbx.app/recording_audio: plays call recording WAV bytes
/// through the earpiece or speaker with scrubbing.
class RecordingAudioPlugin: NSObject, FlutterPlugin {
  private var player: AVAudioPlayer?
  private var useSpeaker = false

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/recording_audio", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(RecordingAudioPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "load":
      guard let args = call.arguments as? [String: Any],
            let typed = args["bytes"] as? FlutterStandardTypedData
      else {
        result(FlutterError(code: "bad_arguments", message: "audio bytes are needed", details: nil))
        return
      }
      useSpeaker = (args["speaker"] as? Bool) ?? useSpeaker
      do {
        try configureSession(speaker: useSpeaker)
        let audio = try AVAudioPlayer(data: typed.data)
        audio.prepareToPlay()
        player?.stop()
        player = audio
        result(["durationMs": Int(audio.duration * 1000)])
      } catch {
        result(FlutterError(code: "load_failed", message: error.localizedDescription, details: nil))
      }
    case "play":
      do {
        try configureSession(speaker: useSpeaker)
        player?.play()
        result(nil)
      } catch {
        result(FlutterError(code: "play_failed", message: error.localizedDescription, details: nil))
      }
    case "pause":
      player?.pause()
      result(nil)
    case "seek":
      let ms = (call.arguments as? [String: Any])?["positionMs"] as? Int ?? 0
      player?.currentTime = max(0, TimeInterval(ms) / 1000.0)
      result(nil)
    case "setRoute":
      useSpeaker = ((call.arguments as? [String: Any])?["speaker"] as? Bool) ?? false
      do {
        try configureSession(speaker: useSpeaker)
        result(nil)
      } catch {
        result(FlutterError(code: "route_failed", message: error.localizedDescription, details: nil))
      }
    case "position":
      if let p = player {
        result([
          "positionMs": Int(p.currentTime * 1000),
          "durationMs": Int(p.duration * 1000),
          "playing": p.isPlaying,
        ])
      } else {
        result(["positionMs": 0, "durationMs": 0, "playing": false])
      }
    case "stop":
      player?.stop()
      player = nil
      try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func configureSession(speaker: Bool) throws {
    let session = AVAudioSession.sharedInstance()
    let options: AVAudioSession.CategoryOptions = speaker
      ? [.defaultToSpeaker, .allowBluetooth, .allowBluetoothA2DP]
      : [.allowBluetooth]
    try session.setCategory(.playAndRecord, mode: .voiceChat, options: options)
    try session.overrideOutputAudioPort(speaker ? .speaker : .none)
    try session.setActive(true)
  }
}
