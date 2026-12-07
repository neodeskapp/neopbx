import AVFoundation
import AuthenticationServices
import Contacts
import Flutter
import Network
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications
import telecom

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
    TelecomRuntime.shared.configureBackgroundEngine { registry in
      Self.registerPlugins(with: registry)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    Self.registerPlugins(with: engineBridge.pluginRegistry)
  }

  private static func registerPlugins(with registry: FlutterPluginRegistry) {
    GeneratedPluginRegistrant.register(with: registry)
    // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
    if let registrar = registry.registrar(forPlugin: "BrowserSignIn") {
      BrowserSignIn.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "AppPermissionsPlugin") {
      AppPermissionsPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "AppSecurityPlugin") {
      AppSecurityPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "DiagnosticsPlugin") {
      DiagnosticsPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "DeviceContacts") {
      DeviceContactsPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "RecordingAudio") {
      RecordingAudioPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "ChatPlatform") {
      ChatPlatformPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "ChatNotifications") {
      ChatNotificationsPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "PhonePlatform") {
      PhonePlatformPlugin.register(with: registrar)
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

/// The channel org.neopbx.app/chat_platform: links in the system browser,
/// file and photo pickers, camera capture, open/save for received files and
/// the private cache directory for per-system chat caches.
class ChatPlatformPlugin: NSObject, FlutterPlugin, UIDocumentPickerDelegate,
  PHPickerViewControllerDelegate, UIImagePickerControllerDelegate,
  UINavigationControllerDelegate, UIDocumentInteractionControllerDelegate
{
  private var pendingResult: FlutterResult?
  private var docInteraction: UIDocumentInteractionController?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "org.neopbx.app/chat_platform", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(ChatPlatformPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "openUrl":
      guard let args = call.arguments as? [String: Any],
            let raw = args["url"] as? String,
            let url = URL(string: raw),
            let scheme = url.scheme?.lowercased(),
            scheme == "http" || scheme == "https",
            let host = url.host,
            !host.isEmpty
      else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { ok in
        result(ok)
      }

    case "cacheDir":
      let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
      guard let root = caches?.appendingPathComponent("neopbx_chat", isDirectory: true) else {
        result(nil)
        return
      }
      do {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        result(root.path)
      } catch {
        result(FlutterError(code: "cache_dir_failed", message: error.localizedDescription, details: nil))
      }

    case "pickFiles":
      guard let presenter = topViewController() else {
        result([])
        return
      }
      pendingResult?(nil)
      pendingResult = result
      let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
      picker.allowsMultipleSelection = true
      picker.delegate = self
      presenter.present(picker, animated: true)

    case "pickPhoto":
      guard let presenter = topViewController() else {
        result(nil)
        return
      }
      pendingResult?(nil)
      pendingResult = result
      var config = PHPickerConfiguration(photoLibrary: .shared())
      config.filter = .images
      config.selectionLimit = 1
      let picker = PHPickerViewController(configuration: config)
      picker.delegate = self
      presenter.present(picker, animated: true)

    case "takePhoto":
      guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
        result(FlutterError(code: "camera_unavailable", message: "Camera not available", details: nil))
        return
      }
      guard let presenter = topViewController() else {
        result(nil)
        return
      }
      pendingResult?(nil)
      pendingResult = result
      let picker = UIImagePickerController()
      picker.sourceType = .camera
      picker.delegate = self
      presenter.present(picker, animated: true)

    case "openFile":
      guard let args = call.arguments as? [String: Any],
            let path = args["path"] as? String,
            let presenter = topViewController()
      else {
        result(false)
        return
      }
      let url = URL(fileURLWithPath: path)
      let fileName = (args["fileName"] as? String) ?? url.lastPathComponent
      let mimeType = (args["mimeType"] as? String) ?? ""
      guard Self.isSafeToOpen(fileName: fileName, mimeType: mimeType) else {
        result(false)
        return
      }
      let interaction = UIDocumentInteractionController(url: url)
      interaction.delegate = self
      docInteraction = interaction
      let opened = interaction.presentPreview(animated: true)
      if !opened {
        presentShareSheet(url: url, from: presenter)
      }
      result(true)

    case "deleteTempFile":
      if let args = call.arguments as? [String: Any],
         let path = args["path"] as? String,
         !path.isEmpty
      {
        deleteTempFile(path: path)
      }
      result(nil)

    case "clearTempFiles":
      clearTempFiles()
      result(nil)

    case "saveFile":
      guard let args = call.arguments as? [String: Any],
            let path = args["path"] as? String,
            let presenter = topViewController()
      else {
        result(false)
        return
      }
      presentShareSheet(url: URL(fileURLWithPath: path), from: presenter)
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func presentShareSheet(url: URL, from presenter: UIViewController) {
    let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
    if let popover = sheet.popoverPresentationController {
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(
        x: presenter.view.bounds.midX,
        y: presenter.view.bounds.midY,
        width: 1,
        height: 1
      )
    }
    presenter.present(sheet, animated: true)
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var top = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  private func copyToTemp(url: URL, preferredName: String? = nil) -> [String: Any]? {
    let fm = FileManager.default
    let dir = fm.temporaryDirectory.appendingPathComponent("neopbx_chat_picked", isDirectory: true)
    try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
    let rawName = preferredName ?? url.lastPathComponent
    let safeName = rawName.replacingOccurrences(of: "[^A-Za-z0-9._-]", with: "_", options: .regularExpression)
    let cleanSafe = (safeName.isEmpty || safeName == "." || safeName == "..") ? "file" : safeName
    let dest = dir.appendingPathComponent("\(UUID().uuidString)_\(cleanSafe)")
    do {
      if fm.fileExists(atPath: dest.path) {
        try fm.removeItem(at: dest)
      }
      try fm.copyItem(at: url, to: dest)
      let attrs = try fm.attributesOfItem(atPath: dest.path)
      let size = (attrs[.size] as? NSNumber)?.intValue ?? 0
      let mime = UTType(filenameExtension: dest.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
      return [
        "path": dest.path,
        "name": rawName,
        "mimeType": mime,
        "sizeBytes": size,
      ]
    } catch {
      return nil
    }
  }

  private func deleteTempFile(path: String) {
    let fm = FileManager.default
    let dir = fm.temporaryDirectory
      .appendingPathComponent("neopbx_chat_picked", isDirectory: true)
      .resolvingSymlinksInPath()
      .standardizedFileURL
    let target = URL(fileURLWithPath: path).resolvingSymlinksInPath().standardizedFileURL
    guard target.deletingLastPathComponent().path == dir.path else { return }
    try? fm.removeItem(at: target)
  }

  private func clearTempFiles() {
    let fm = FileManager.default
    let dir = fm.temporaryDirectory.appendingPathComponent("neopbx_chat_picked", isDirectory: true)
    try? fm.removeItem(at: dir)
  }

  private static let blockedOpenExt: Set<String> = [
    "apk", "aab", "dex", "jar", "html", "htm", "xhtml", "svg", "svgz",
    "mobileconfig", "exe", "msi", "bat", "cmd", "com", "scr", "ps1", "vbs",
    "js", "mjs", "sh", "command", "app", "pkg", "dmg",
  ]

  private static let blockedOpenMime: Set<String> = [
    "application/vnd.android.package-archive",
    "text/html",
    "application/xhtml+xml",
    "image/svg+xml",
    "application/x-apple-aspen-config",
    "text/javascript",
    "application/javascript",
    "application/x-msdownload",
    "application/x-sh",
  ]

  private static func isSafeToOpen(fileName: String, mimeType: String) -> Bool {
    let trimmed = fileName.trimmingCharacters(in: CharacterSet(charactersIn: ". \t\r\n"))
    let ext = URL(fileURLWithPath: trimmed).pathExtension.lowercased()
    if blockedOpenExt.contains(ext) { return false }
    let cleanMime = mimeType.split(separator: ";").first?
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased() ?? ""
    if blockedOpenMime.contains(cleanMime) { return false }
    return true
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    let callback = pendingResult
    pendingResult = nil
    let files = urls.compactMap { copyToTemp(url: $0) }
    callback?(files)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    let callback = pendingResult
    pendingResult = nil
    callback?([])
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    let callback = pendingResult
    pendingResult = nil
    guard let item = results.first?.itemProvider else {
      callback?(nil)
      return
    }
    let typeId = item.registeredTypeIdentifiers.first ?? UTType.image.identifier
    item.loadFileRepresentation(forTypeIdentifier: typeId) { [weak self] url, _ in
      var picked: [String: Any]? = nil
      if let url = url {
        let name = item.suggestedName.map { base in
          let ext = url.pathExtension
          return ext.isEmpty ? base : "\(base).\(ext)"
        } ?? url.lastPathComponent
        picked = self?.copyToTemp(url: url, preferredName: name)
      }
      DispatchQueue.main.async {
        callback?(picked)
      }
    }
  }

  func imagePickerController(
    _ picker: UIImagePickerController,
    didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
  ) {
    picker.dismiss(animated: true)
    let callback = pendingResult
    pendingResult = nil
    guard let image = info[.originalImage] as? UIImage,
          let data = image.jpegData(compressionQuality: 0.9)
    else {
      callback?(nil)
      return
    }
    let fm = FileManager.default
    let dir = fm.temporaryDirectory.appendingPathComponent("neopbx_chat_picked", isDirectory: true)
    try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
    let name = "photo_\(Int(Date().timeIntervalSince1970)).jpg"
    let dest = dir.appendingPathComponent("\(UUID().uuidString)_\(name)")
    do {
      try data.write(to: dest, options: .atomic)
      callback?([
        "path": dest.path,
        "name": name,
        "mimeType": "image/jpeg",
        "sizeBytes": data.count,
      ])
    } catch {
      callback?(nil)
    }
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    picker.dismiss(animated: true)
    let callback = pendingResult
    pendingResult = nil
    callback?(nil)
  }

  func documentInteractionControllerViewControllerForPreview(
    _ controller: UIDocumentInteractionController
  ) -> UIViewController {
    return topViewController() ?? UIViewController()
  }
}

/// The channel org.neopbx.app/chat_notifications: local notifications for
/// background messages and push wakes, with inline reply and tap-to-open.
class ChatNotificationsPlugin: NSObject, FlutterPlugin, UNUserNotificationCenterDelegate {
  private static let categoryId = "NEOPBX_CHAT_MESSAGE"
  private static let replyActionId = "NEOPBX_CHAT_REPLY"
  private static var shared: ChatNotificationsPlugin?

  private let channel: FlutterMethodChannel

  init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "org.neopbx.app/chat_notifications",
      binaryMessenger: registrar.messenger()
    )
    let plugin = ChatNotificationsPlugin(channel: channel)
    shared = plugin
    registrar.addMethodCallDelegate(plugin, channel: channel)
    UNUserNotificationCenter.current().delegate = plugin
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let center = UNUserNotificationCenter.current()
    let args = call.arguments as? [String: Any] ?? [:]

    switch call.method {
    case "initialize":
      let replyLabel = (args["replyLabel"] as? String) ?? "Reply"
      let replyHint = (args["replyHint"] as? String) ?? "Write a reply"
      let replyAction = UNTextInputNotificationAction(
        identifier: Self.replyActionId,
        title: replyLabel,
        options: [],
        textInputButtonTitle: replyLabel,
        textInputPlaceholder: replyHint
      )
      let category = UNNotificationCategory(
        identifier: Self.categoryId,
        actions: [replyAction],
        intentIdentifiers: [],
        options: []
      )
      center.setNotificationCategories([category])
      center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
        DispatchQueue.main.async {
          result(nil)
        }
      }

    case "showMessage":
      guard let systemId = args["systemId"] as? String,
            let conversationId = args["conversationId"] as? String,
            let title = args["title"] as? String,
            let body = args["body"] as? String
      else {
        result(nil)
        return
      }
      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default
      content.categoryIdentifier = Self.categoryId
      content.threadIdentifier = "neopbx-chat-\(systemId)-\(conversationId)"
      content.userInfo = [
        "systemId": systemId,
        "conversationId": conversationId,
        "messageId": (args["messageId"] as? String) ?? "",
      ]
      let id = "neopbx-chat-\(systemId)-\(conversationId)"
      let request = UNNotificationRequest(identifier: id, content: content, trigger: nil)
      center.add(request) { _ in
        DispatchQueue.main.async {
          result(nil)
        }
      }

    case "cancelConversation":
      guard let systemId = args["systemId"] as? String,
            let conversationId = args["conversationId"] as? String
      else {
        result(nil)
        return
      }
      let id = "neopbx-chat-\(systemId)-\(conversationId)"
      center.removeDeliveredNotifications(withIdentifiers: [id])
      center.removePendingNotificationRequests(withIdentifiers: [id])
      result(nil)

    case "cancelSystem":
      guard let systemId = args["systemId"] as? String else {
        result(nil)
        return
      }
      center.getDeliveredNotifications { list in
        let ids = list.compactMap { n -> String? in
          (n.request.content.userInfo["systemId"] as? String) == systemId ? n.request.identifier : nil
        }
        center.removeDeliveredNotifications(withIdentifiers: ids)
      }
      center.getPendingNotificationRequests { list in
        let ids = list.compactMap { req -> String? in
          (req.content.userInfo["systemId"] as? String) == systemId ? req.identifier : nil
        }
        center.removePendingNotificationRequests(withIdentifiers: ids)
      }
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .sound])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let info = response.notification.request.content.userInfo
    if let systemId = info["systemId"] as? String,
       let conversationId = info["conversationId"] as? String
    {
      if response.actionIdentifier == Self.replyActionId,
         let textResponse = response as? UNTextInputNotificationResponse
      {
        DispatchQueue.main.async {
          self.channel.invokeMethod("onNotificationReply", arguments: [
            "systemId": systemId,
            "conversationId": conversationId,
            "replyText": textResponse.userText,
          ])
        }
      } else if response.actionIdentifier == UNNotificationDefaultActionIdentifier {
        DispatchQueue.main.async {
          self.channel.invokeMethod("onNotificationOpen", arguments: [
            "systemId": systemId,
            "conversationId": conversationId,
          ])
        }
      }
    }
    completionHandler()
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
    case "bluetoothStatus", "requestBluetooth":
      // iOS routes call audio to paired Bluetooth headsets via AVAudioSession /
      // CallKit without requiring NSBluetoothAlwaysUsageDescription.
      result("granted")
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

/// Channels `org.neopbx.app/phone` and `org.neopbx.app/connectivity`:
/// emergency dialer handoff, country ISO code, device model and NWPathMonitor
/// network updates for SIP/ICE recovery.
class PhonePlatformPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private var monitor: NWPathMonitor?
  private let queue = DispatchQueue(label: "org.neopbx.app.connectivity")
  private var eventSink: FlutterEventSink?
  private var latestStatus = "unknown"

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = PhonePlatformPlugin()
    let method = FlutterMethodChannel(name: "org.neopbx.app/phone", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: method)
    let events = FlutterEventChannel(name: "org.neopbx.app/connectivity", binaryMessenger: registrar.messenger())
    events.setStreamHandler(instance)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "openDialer":
      guard let args = call.arguments as? [String: Any],
            let raw = args["number"] as? String
      else {
        result(false)
        return
      }
      let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
      let allowed = CharacterSet(charactersIn: "+0123456789*#")
      let encoded = cleaned.addingPercentEncoding(withAllowedCharacters: allowed) ?? cleaned
      guard !encoded.isEmpty, let url = URL(string: "tel:\(encoded)") else {
        result(false)
        return
      }
      DispatchQueue.main.async {
        UIApplication.shared.open(url, options: [:]) { ok in
          result(ok)
        }
      }
    case "countryIso":
      if #available(iOS 16.0, *) {
        result(Locale.current.region?.identifier.uppercased())
      } else {
        result(Locale.current.regionCode?.uppercased())
      }
    case "deviceModel":
      result(UIDevice.current.model)
    case "networkStatus":
      result(latestStatus)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    let pathMonitor = NWPathMonitor()
    pathMonitor.pathUpdateHandler = { [weak self] path in
      let status = Self.classify(path: path)
      self?.latestStatus = status
      DispatchQueue.main.async {
        self?.eventSink?(status)
      }
    }
    pathMonitor.start(queue: queue)
    monitor = pathMonitor
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    monitor?.cancel()
    monitor = nil
    eventSink = nil
    return nil
  }

  private static func classify(path: NWPath) -> String {
    guard path.status == .satisfied else { return "none" }
    if path.usesInterfaceType(.wifi) { return "wifi" }
    if path.usesInterfaceType(.cellular) { return "cellular" }
    if path.usesInterfaceType(.wiredEthernet) { return "ethernet" }
    return "unknown"
  }
}
