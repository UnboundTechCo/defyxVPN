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
    restoreLastPosition()
    observePositionChanges()
  }

  private func restoreLastPosition() {
    let defaults = UserDefaults.standard
    let x = defaults.object(forKey: "window.x") as? Double
    let y = defaults.object(forKey: "window.y") as? Double

    if let x, let y,
       isTitleBarReachable(NSRect(x: x, y: y, width: frame.width, height: frame.height)) {
      setFrameOrigin(NSPoint(x: x, y: y))
      return
    }

    guard let screen = NSScreen.screens.first else { center(); return }
    let visible = screen.visibleFrame
    setFrameOrigin(NSPoint(
      x: visible.midX - frame.width / 2,
      y: visible.midY - frame.height / 2))
  }

  /// Showing a window, macOS moves it fully onto the screen, which would undo
  /// (and then save over) a restored position past an edge.
  override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
    isTitleBarReachable(frameRect)
      ? frameRect : super.constrainFrameRect(frameRect, to: screen)
  }

  private func isTitleBarReachable(_ frame: NSRect) -> Bool {
    MainFlutterWindow.isTitleBarReachable(
      frame,
      titleBarHeight: frame.height - contentRect(forFrameRect: frame).height,
      in: NSScreen.screens.map(\.visibleFrame))
  }

  /// Whether a window at `frame` could still be dragged: its title bar has to be
  /// on a screen, clear of the menu bar and the Dock. The rest of the window may
  /// lie behind the Dock or past an edge, where people do put it.
  static func isTitleBarReachable(
    _ frame: NSRect, titleBarHeight: CGFloat, in visibleFrames: [NSRect]
  ) -> Bool {
    visibleFrames.contains { visible in
      let width = min(frame.maxX, visible.maxX) - max(frame.minX, visible.minX)
      return width >= 100 &&
        frame.maxY <= visible.maxY &&
        frame.maxY - titleBarHeight >= visible.minY
    }
  }

  private func observePositionChanges() {
    let center = NotificationCenter.default
    center.addObserver(
      self,
      selector: #selector(savePosition),
      name: NSWindow.didMoveNotification,
      object: self)
  }

  @objc private func savePosition() {
    guard !isMiniaturized else { return }
    let frame = frame
    let defaults = UserDefaults.standard
    defaults.set(frame.origin.x, forKey: "window.x")
    defaults.set(frame.origin.y, forKey: "window.y")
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
