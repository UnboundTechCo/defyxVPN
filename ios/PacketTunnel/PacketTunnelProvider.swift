import IosDXcore
import NetworkExtension
import WidgetKit
import os.log

class PacketTunnelProvider: NEPacketTunnelProvider {

    private let tunnelAddress = "172.18.0.1"
    private let tunnelMask = "255.255.255.252"
    private let tunnelAddress6 = "fdfe:dcba:9876::1"
    private let tunnelPrefix6: NSNumber = 126
    private let tunnelDns = "172.18.0.2"
    private let tunnelMtu = 1500

    private var appliedSettings: NEPacketTunnelNetworkSettings?
    private var logTimer: Timer?

    override init() {
        super.init()
        TunnelCrashRecorder.install()
        let progressStream = ProgressStreamHandler()
        IosSetProgressListener(progressStream)
        IosSetCrashCallback(TunnelPanicListener())
    }

    override func startTunnel(
        options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void
    ) {
        os_log("Starting sing-box tunnel...")

        let settings = tunnelSettings()

        setTunnelNetworkSettings(settings) { [weak self] error in
            if let error = error {
                os_log("Failed to apply tunnel settings: %{public}@", error.localizedDescription)
                completionHandler(error)
                return
            }

            self?.appliedSettings = settings
            os_log("Tunnel settings applied, waiting for the core to be ready")
            completionHandler(nil)
            Self.reloadControl()
        }
    }

    // The Control Center control (DefyxControls) shows whether the tunnel is
    // up. The tunnel also goes up and down while the app isn't running: from
    // Settings, or when iOS stops it.
    private static func reloadControl() {
        if #available(iOS 18.0, *) {
            ControlCenter.shared.reloadControls(ofKind: "de.unboundtech.defyxvpn.vpn")
        }
    }

    private func tunnelSettings() -> NEPacketTunnelNetworkSettings {
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: tunnelAddress)

        let ipv4 = NEIPv4Settings(addresses: [tunnelAddress], subnetMasks: [tunnelMask])
        ipv4.includedRoutes = [NEIPv4Route.default()]
        settings.ipv4Settings = ipv4

        let ipv6 = NEIPv6Settings(
            addresses: [tunnelAddress6], networkPrefixLengths: [tunnelPrefix6])
        ipv6.includedRoutes = [NEIPv6Route.default()]
        settings.ipv6Settings = ipv6

        let dns = NEDNSSettings(servers: [tunnelDns])
        dns.matchDomains = [""]
        settings.dnsSettings = dns

        settings.mtu = NSNumber(value: tunnelMtu)

        return settings
    }

    private func clearDnsCache(completion: @escaping () -> Void) {
        guard let settings = appliedSettings else {
            completion()
            return
        }

        reasserting = true
        setTunnelNetworkSettings(nil) { [weak self] _ in
            guard let self = self else {
                completion()
                return
            }
            self.setTunnelNetworkSettings(settings) { _ in
                self.reasserting = false
                os_log("System dns cache dropped")
                completion()
            }
        }
    }

    override func stopTunnel(
        with reason: NEProviderStopReason, completionHandler: @escaping () -> Void
    ) {
        os_log("VPN stopped with reason: %d", reason.rawValue)
        os_log("Stopping VPN tunnel...")
        IosStopTunnel()
        IosStopVPN()
        os_log("Tunnel stopped successfully.")
        completionHandler()
        Self.reloadControl()
    }

    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        guard let json = try? JSONSerialization.jsonObject(with: messageData, options: []),
            let dict = json as? [String: String],
            let command = dict["command"]
        else {
            os_log("Invalid JSON or missing command.")
            completionHandler?(nil)
            return
        }

        os_log("Received command: %@", command)

        switch command {
        case "START_TUNNEL":
            IosSetSplitTunnel(dict["mode"] ?? "off", dict["rules"] ?? "[]", dict["apps"] ?? "[]")
            let success = IosStartTunnel(0)
            let response = success ? "TUNNEL_STARTED" : "TUNNEL_ERROR"
            os_log("Tunnel: %{public}@", response)
            if success {
                clearDnsCache {
                    completionHandler?(response.data(using: .utf8))
                }
            } else {
                completionHandler?(response.data(using: .utf8))
            }

        case "MEASURE_PING":
            do {
                let ping = IosMeasurePing()
                let response = String(describing: ping)
                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError", code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"])
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "GET_FLAG":
            do {
                let flag = IosGetFlag()
                let response: String = flag

                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError", code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"])
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "START_VPN":
            do {
                let cacheDir = dict["cacheDir"] ?? ""
                let flowLine = dict["flowLine"] ?? ""
                let pattern = dict["pattern"] ?? ""
                let deepScan = dict["deepScan"] ?? "false"
                let deepScanBool = Bool(deepScan) ?? false
                let healthCheck = dict["healthCheck"] ?? "false"
                let healthCheckBool = Bool(healthCheck) ?? false

                IosStartVPN(cacheDir, flowLine, pattern,deepScanBool, healthCheckBool)

                let response = "VPN started successfully"

                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError", code: -1,
                        userInfo: [
                            NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"
                        ])
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "STOP_VPN":
            do {
                IosStopVPN()
                let response = "VPN_STOPPED"
                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError", code: -1,
                        userInfo: [
                            NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"
                        ])
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "SET_ASN_NAME":
            do {
                IosSetAsnName()
                let response = "ASN_NAME_SET"
                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError", code: -1,
                        userInfo: [
                            NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"
                        ])
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "SET_TIMEZONE":
            do {
                let timezone = dict["timezone"] ?? "0.0"
                let timezoneFloat = Float(timezone) ?? 0
                let success = IosSetTimeZone(timezoneFloat)

                let response: String
                if success {
                    os_log("local time zone set successfully")
                    response = "LOCAL_TIMEZONE_SET"
                } else {
                    os_log(
                        "Failed to set local time zone: %{public}@", String(describing: success))
                    response = "LOCAL_TIMEZONE_ERROR: \(success)"
                }

                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError", code: -1,
                        userInfo: [
                            NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"
                        ])
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "GET_FLOW_LINE":
            do {
                let isTest = dict["isTest"] ?? "false"
                let isTestBool = Bool(isTest) ?? false
                let token = dict["token"] ?? ""
                let flowLine = IosGetFlowLine(isTestBool, token)
                let response: String = flowLine

                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"]
                    )
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }
        case "GET_CACHED_FLOW_LINE":
            do {
                let flowLine = IosGetCachedFlowLine()
                let response: String = flowLine

                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"]
                    )
                }
                
                }catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "DECODE_VERIFY_FLOWLINE":
            do {
                let flowLine = dict["flowLine"] ?? ""
                let decodedFlowLine = IosDecodeAndVerifyFlowline(flowLine)
                let response: String = decodedFlowLine

                if let data = response.data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"]
                    )
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        case "SET_CACHE_DIR":
            do {
                let cacheDir = dict["cacheDir"] ?? ""
                IosSetCacheDir(cacheDir)
                
                if let data = "true".data(using: .utf8) {
                    completionHandler?(data)
                } else {
                    throw NSError(
                        domain: "EncodingError",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to encode response to UTF-8"]
                    )
                }
            } catch {
                print("Error: \(error.localizedDescription)")
                completionHandler?(nil)
            }

        default:
            os_log("⚠️ Unknown command received.")
            completionHandler?(nil)
        }
    }

    override func sleep(completionHandler: @escaping () -> Void) {
        os_log("😴 Tunnel going to sleep...")
        completionHandler()
    }

    override func wake() {
        os_log("🔄 Tunnel waking up...")
    }

    func getLogFilePath() -> String {
        guard
            let groupURL = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.de.unboundtech.defyxvpn")
        else {
            os_log("Error getting file path..")
            return "/dev/null"
        }
        let path = groupURL.appendingPathComponent("warp_logs.txt").path
        os_log("FilePath received %@", path)
        return path
    }

}

class ProgressStreamHandler: NSObject, IosProgressListenerProtocol {
    private let lock = NSLock()

    func onProgress(_ msg: String?) {
        guard let defaults = UserDefaults(suiteName: "group.de.unboundtech.defyxvpn") else {
            return
        }
        lock.lock()
        defer { lock.unlock() }
        let progress = defaults.dictionary(forKey: "vpn_progress")
        var seqs = progress?["seq"] as? [Int] ?? []
        var lines = progress?["lines"] as? [String] ?? []
        if seqs.count != lines.count {
            seqs = []
            lines = []
        }
        let read = defaults.integer(forKey: "vpn_progress_read")
        let next = max(seqs.last ?? 0, read) + 1
        let unread = seqs.firstIndex { $0 > read } ?? seqs.count
        seqs.removeFirst(unread)
        lines.removeFirst(unread)
        seqs.append(next)
        lines.append(msg ?? "")
        if lines.count > 500 {
            let oldest = lines.firstIndex { !$0.hasPrefix("Data: ") } ?? 0
            seqs.remove(at: oldest)
            lines.remove(at: oldest)
        }
        defaults.set(["seq": seqs, "lines": lines], forKey: "vpn_progress")
        defaults.synchronize()
    }
}

/// Crashes inside the tunnel extension that nothing else sees: there is no
/// Crashlytics in the extension. Written to the app group's directory; the
/// app reports them on its next start (TunnelCrashLog in
/// lib/shared/services/go_crash.dart). Go crashes have their own log.
///
/// - Uncaught Objective-C exceptions (a NetworkExtension or Foundation call
///   refusing what it was given).
/// - Swift runtime traps (a force unwrap of nil, an index out of range,
///   fatalError): SIGTRAP on arm64, SIGILL on Intel. Also SIGABRT.
///
/// The Go runtime, linked in as an archive, only claims SIGSEGV, SIGBUS,
/// SIGFPE, SIGPIPE and its preemption signal (sigInstallGoHandler in
/// runtime/signal_unix.go), so these handlers sit beside it, not in its way.
enum TunnelCrashRecorder {
    // All prepared in install(): a signal handler may only make
    // async-signal-safe calls, so it allocates nothing and touches no
    // Swift object that isn't ready.
    private static var path: UnsafeMutablePointer<CChar>?
    private static var frames: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
    private static var trapHeader: UnsafeMutablePointer<CChar>?
    private static var illegalHeader: UnsafeMutablePointer<CChar>?
    private static var abortHeader: UnsafeMutablePointer<CChar>?
    private static let frameCapacity: Int32 = 128

    static func install() {
        guard
            let dir = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.de.unboundtech.defyxvpn"
            )?.appendingPathComponent("defyx")
        else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        path = strdup(dir.appendingPathComponent("tunnel-exception.log").path)
        frames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(
            capacity: Int(frameCapacity))
        trapHeader = strdup("SIGTRAP: Swift runtime trap in the tunnel extension\n")
        illegalHeader = strdup("SIGILL: Swift runtime trap in the tunnel extension\n")
        abortHeader = strdup("SIGABRT: abort in the tunnel extension\n")

        NSSetUncaughtExceptionHandler { exception in
            guard let path = TunnelCrashRecorder.path else { return }
            let text =
                "\(exception.name.rawValue): \(exception.reason ?? "")\n"
                + exception.callStackSymbols.joined(separator: "\n") + "\n"
            // abort() follows, and its handler adds to this file.
            try? text.write(
                toFile: String(cString: path), atomically: true, encoding: .utf8)
        }

        for sig in [SIGTRAP, SIGILL, SIGABRT] {
            var action = sigaction()
            action.__sigaction_u.__sa_sigaction = { sig, _, _ in
                TunnelCrashRecorder.record(sig)
            }
            action.sa_flags = SA_SIGINFO
            sigemptyset(&action.sa_mask)
            sigaction(sig, &action, nil)
        }
    }

    private static func record(_ sig: Int32) {
        if let path, let frames {
            let fd = open(path, O_WRONLY | O_CREAT | O_APPEND, 0o644)
            if fd >= 0 {
                let header =
                    sig == SIGTRAP ? trapHeader : sig == SIGILL ? illegalHeader : abortHeader
                if let header {
                    _ = write(fd, header, strlen(header))
                }
                // Frames as "image address image + offset": symbolicate
                // with atos and the build's dSYM.
                let count = backtrace(frames, frameCapacity)
                backtrace_symbols_fd(frames, count, fd)
                close(fd)
            }
        }
        // The default action again. A trap re-runs its instruction once this
        // returns and ends the process as before, with Apple's crash report
        // still pointing at it; abort() raises again itself.
        signal(sig, SIG_DFL)
    }
}

/// Panics the core recovers from in the extension, into the same app-group
/// list as the app's own (CrashStreamHandlerIOS): the app forwards them to
/// Crashlytics (AppDelegate.getCrashes). Before, the extension registered
/// no crash callback and they were lost.
class TunnelPanicListener: NSObject, IosCrashListenerProtocol {
    func onCrash(_ functionName: String?, errorMessage: String?, stackTrace: String?) {
        guard let defaults = UserDefaults(suiteName: "group.de.unboundtech.defyxvpn") else {
            return
        }
        var crashes = defaults.array(forKey: "go_crashes") as? [[String: String]] ?? []
        crashes.append([
            "functionName": functionName ?? "unknown",
            "errorMessage": errorMessage ?? "unknown",
            "stackTrace": stackTrace ?? "",
            "platform": "ios-tunnel",
            "timestamp": ISO8601DateFormatter().string(from: Date()),
        ])
        if crashes.count > 100 { crashes = Array(crashes.suffix(100)) }
        defaults.set(crashes, forKey: "go_crashes")
        defaults.synchronize()
    }
}
