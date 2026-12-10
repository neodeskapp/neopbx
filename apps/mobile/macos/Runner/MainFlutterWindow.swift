import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    // A narrow, tall window like a phone standing on the screen.
    self.setContentSize(NSSize(width: 400, height: 760))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    DesktopPlugins.register(with: flutterViewController)

    super.awakeFromNib()

    // Started at sign-in (the launch agent passes --hidden): there, but not
    // in the way.
    if CommandLine.arguments.contains("--hidden") {
      DispatchQueue.main.async { self.miniaturize(nil) }
    }
  }
}
