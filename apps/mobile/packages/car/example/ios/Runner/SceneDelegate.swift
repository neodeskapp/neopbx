import Flutter
import UIKit

#if NEOPBX_CARPLAY_ENABLED
import neopbx_car_carplay
#endif

class SceneDelegate: FlutterSceneDelegate {
  #if NEOPBX_CARPLAY_ENABLED
  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    if NeoPbxCarPlayIntegration.handleUserActivity(userActivity) {
      return
    }
    super.scene(scene, continue: userActivity)
  }
  #endif
}
