import Flutter
import UIKit
import neopbx_car

class SceneDelegate: FlutterSceneDelegate {
  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    if NeopbxCarPlugin.handleUserActivity(userActivity) {
      return
    }
    super.scene(scene, continue: userActivity)
  }
}
