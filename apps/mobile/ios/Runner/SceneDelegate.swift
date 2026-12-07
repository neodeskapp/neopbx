import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var privacyCover: UIView?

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
    guard AppSecurityState.shared.enabled, let targetWindow = sceneWindow, privacyCover == nil else { return }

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
    privacyCover = cover
  }
}
