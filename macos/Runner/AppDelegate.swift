import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}

/// The app's own channels. Registered by MainFlutterWindow right where the
/// engine is made, before Dart runs: registered later (in
/// applicationDidFinishLaunching, as before), Dart could listen first and
/// get MissingPluginException for com.defyx.vpn_events (Crashlytics).
enum DefyxChannels {
  private static var vpnPlugin: VpnPlugin?

  static func register(with controller: FlutterViewController) {
    let vpnPlugin = VpnPlugin()
    self.vpnPlugin = vpnPlugin
    let messenger = controller.engine.binaryMessenger

    let channel = FlutterMethodChannel(name: "com.defyx.vpn", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      vpnPlugin.handleMethodCall(call, result: result)
    }

    let eventChannel = FlutterEventChannel(
      name: "com.defyx.vpn_events", binaryMessenger: messenger)
    eventChannel.setStreamHandler(StatusStreamHandler(plugin: vpnPlugin))

    let progressChannel = FlutterEventChannel(
      name: "com.defyx.progress_events", binaryMessenger: messenger)
    let progressHandler = ProgressStreamHandler()
    progressChannel.setStreamHandler(progressHandler)

    let crashChannel = FlutterEventChannel(
      name: "com.defyx.crash_events", binaryMessenger: messenger)
    let crashHandler = CrashStreamHandler()
    crashChannel.setStreamHandler(crashHandler)

    // The Control Center control left a request (VpnControlShared.swift):
    // Dart takes it, also when the app is already in front, which clicking
    // the control in the menu bar leaves it.
    let controlChannel = FlutterMethodChannel(
      name: "com.defyx.vpn_control", binaryMessenger: messenger)
    VpnControl.observeRequests {
      controlChannel.invokeMethod("requestLeft", arguments: nil)
    }

    getLogs(progressHandler)
    getCrashes(crashHandler)
  }

  /// Recovered Go panics from the app's core and the tunnel extension's,
  /// collected in the app group (CrashStreamHandlerMacOS,
  /// TunnelPanicListener), to Dart, which reports them (vpn.dart).
  static func getCrashes(_ crashHandler: CrashStreamHandler) {
    Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
      guard let defaults = UserDefaults(suiteName: "group.de.unboundtech.defyxvpn"),
        let crashes = defaults.array(forKey: "go_crashes") as? [[String: String]],
        !crashes.isEmpty
      else { return }

      for crash in crashes {
        crashHandler.send(crash)
      }

      var current = defaults.array(forKey: "go_crashes") as? [[String: String]] ?? []
      if current.count >= crashes.count {
        current.removeFirst(crashes.count)
      } else {
        current.removeAll()
      }
      defaults.set(current, forKey: "go_crashes")
      defaults.synchronize()
    }
  }

  static func getLogs(_ progressHandler: ProgressStreamHandler) {
    Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
      for line in ProgressStreamHandlerMacOS.take() {
        progressHandler.send(line)
      }

      guard let defaults = UserDefaults(suiteName: "group.de.unboundtech.defyxvpn") else { return }

      if let logs = defaults.stringArray(forKey: "vpn_logs"), !logs.isEmpty {
        for line in logs {
          progressHandler.send(line)
        }
        var current = defaults.stringArray(forKey: "vpn_logs") ?? []
        current.removeFirst(min(logs.count, current.count))
        defaults.set(current, forKey: "vpn_logs")
        defaults.synchronize()
      }

      guard let progress = defaults.dictionary(forKey: "vpn_progress"),
        let seqs = progress["seq"] as? [Int],
        let lines = progress["lines"] as? [String],
        seqs.count == lines.count
      else { return }

      let read = defaults.integer(forKey: "vpn_progress_read")
      var last = read
      var unread: [String] = []
      var dropped = 0
      for (seq, line) in zip(seqs, lines) where seq > last {
        dropped += seq - last - 1
        unread.append(line)
        last = seq
      }

      if dropped > 0 {
        progressHandler.send("[\(dropped) log lines dropped before the app read them]")
      }
      for line in unread {
        progressHandler.send(line)
      }

      if last != read {
        defaults.set(last, forKey: "vpn_progress_read")
        defaults.synchronize()
      }
    }
  }
}

class ProgressStreamHandler: NSObject, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }

  func send(_ log: String) {
    eventSink?(log)
  }
}

class StatusStreamHandler: NSObject, FlutterStreamHandler {
  private let plugin: VpnPlugin

  init(plugin: VpnPlugin) {
    self.plugin = plugin
    super.init()
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    plugin.setEventSink(events)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    plugin.setEventSink({ _ in })
    return nil
  }
}

class CrashStreamHandler: NSObject, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }

  func send(_ crashInfo: [String: String]) {
    eventSink?(crashInfo)
  }
}
