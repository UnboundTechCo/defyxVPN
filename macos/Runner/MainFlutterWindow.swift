import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private static let phoneContentSize = NSSize(width: 393, height: 740)

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    applyPhoneSize()

    RegisterGeneratedPlugins(registry: flutterViewController)
    DefyxChannels.register(with: flutterViewController)

    super.awakeFromNib()
  }

  private func applyPhoneSize() {
    let size = fittedPhoneContentSize()
    styleMask.remove(.resizable)
    contentMinSize = size
    contentMaxSize = size
    setContentSize(size)
    center()
  }

  private func fittedPhoneContentSize() -> NSSize {
    let target = MainFlutterWindow.phoneContentSize
    guard let visible = (screen ?? NSScreen.main)?.visibleFrame else { return target }
    let chromeHeight = frameRect(forContentRect: NSRect(origin: .zero, size: target)).height - target.height
    let availableHeight = (visible.height - chromeHeight).rounded(.down)
    guard availableHeight < target.height else { return target }
    let scale = availableHeight / target.height
    return NSSize(width: (target.width * scale).rounded(.down), height: availableHeight)
  }
}
