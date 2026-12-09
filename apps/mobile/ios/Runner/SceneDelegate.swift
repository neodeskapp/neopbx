import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var privacyCover: UIView?

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for context in connectionOptions.urlContexts {
      EnrolmentPlugin.deliver(url: context.url)
    }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    var handled = false
    for context in URLContexts {
      if EnrolmentPlugin.deliver(url: context.url) {
        handled = true
      }
    }
    if !handled {
      super.scene(scene, openURLContexts: URLContexts)
    }
  }

  #if NEOPBX_CARPLAY_ENABLED
  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    if NeoPbxCarPlayIntegration.handleUserActivity(userActivity) {
      return
    }
    super.scene(scene, continue: userActivity)
  }
  #endif

  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    showPrivacyCoverIfNeeded(in: scene)
  }

  override func sceneDidEnterBackground(_ scene: UIScene) {
    super.sceneDidEnterBackground(scene)
    showPrivacyCoverIfNeeded(in: scene)
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }

  private func showPrivacyCoverIfNeeded(in scene: UIScene) {
    let sceneWindow = window
      ?? (scene as? UIWindowScene)?.windows.first(where: { $0.isKeyWindow })
      ?? (scene as? UIWindowScene)?.windows.first
    guard let targetWindow = sceneWindow else { return }
    if let existing = privacyCover {
      if AppSecurityState.shared.enabled {
        existing.frame = targetWindow.bounds
        targetWindow.bringSubviewToFront(existing)
        existing.layoutIfNeeded()
      } else {
        existing.removeFromSuperview()
        privacyCover = nil
      }
      return
    }
    guard AppSecurityState.shared.enabled else { return }

    let isDark = targetWindow.traitCollection.userInterfaceStyle == .dark
    let cover = UIView(frame: targetWindow.bounds)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.backgroundColor = isDark
      ? UIColor(red: 20.0 / 255.0, green: 22.0 / 255.0, blue: 22.0 / 255.0, alpha: 1.0)
      : UIColor.white

    let assetName = isDark ? "assets/logo/logo-on-dark-128h.png" : "assets/logo/logo-on-light-128h.png"
    let assetKey = FlutterDartProject.lookupKey(forAsset: assetName)
    let logoImage: UIImage?
    if let path = Bundle.main.path(forResource: assetKey, ofType: nil), let img = UIImage(contentsOfFile: path) {
      logoImage = img
    } else {
      logoImage = UIImage(named: "LaunchImage")
    }
    if let logoImage = logoImage {
      let imageView = UIImageView(image: logoImage)
      imageView.contentMode = .scaleAspectFit
      imageView.translatesAutoresizingMaskIntoConstraints = false
      cover.addSubview(imageView)
      NSLayoutConstraint.activate([
        imageView.centerXAnchor.constraint(equalTo: cover.centerXAnchor),
        imageView.centerYAnchor.constraint(equalTo: cover.centerYAnchor),
        imageView.heightAnchor.constraint(equalToConstant: 34),
        imageView.widthAnchor.constraint(lessThanOrEqualTo: cover.widthAnchor, multiplier: 0.7),
      ])
    }

    targetWindow.addSubview(cover)
    targetWindow.bringSubviewToFront(cover)
    cover.layoutIfNeeded()
    privacyCover = cover
  }
}
