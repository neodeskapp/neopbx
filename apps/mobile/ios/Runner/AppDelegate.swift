import AuthenticationServices
import Flutter
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ChatPlatform") {
      ChatPlatformPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ChatNotifications") {
      ChatNotificationsPlugin.register(with: registrar)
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
