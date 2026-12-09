import Combine
import Flutter
import Foundation
import IosDXcore
import NetworkExtension
import os.log

@available(iOS 14.2, *)
class VpnPlugin: VpnStatusDelegate {

    private var flutterResult: FlutterResult?
    private var eventSink: FlutterEventSink?
    /// Set by AppDelegate; status is only sent while the engine runs.
    var engineGate: EngineGate?
    private var connectionMethod: String?
    private let goQueue = DispatchQueue(label: "go.runtime.queue", qos: .userInitiated)

    init() {
        VpnService.shared.statusDelegate = self
        let progressStream = ProgressStreamHandlerIOS()
        IosSetProgressListener(progressStream)
        
        // Set up crash callback
        let crashHandler = CrashStreamHandlerIOS()
        IosSetCrashCallback(crashHandler)
    }

    // MARK: - Event Sink
    func setEventSink(_ sink: @escaping FlutterEventSink) {
        self.eventSink = sink

        // Always try to load the manager first to ensure we have the latest connection state
        VpnService.shared.loadManager { success in
            if success, let status = VpnService.shared.manager?.connection.status {
                self.sendVpnStatusToFlutter(status)
            } else {
                self.sendVpnStatusToFlutter(.disconnected)
            }
        }
    }

    private func sendVpnStatusToFlutter(_ status: NEVPNStatus) {
        // Channels are main-thread only.
        guard Thread.isMainThread else {
            DispatchQueue.main.async { self.sendVpnStatusToFlutter(status) }
            return
        }
        // A stopped engine would raise an exception that ends the app; Dart
        // asks for the status again when it next listens (setEventSink).
        guard engineGate?.isRunning ?? true else { return }
        var statusString = ""

        switch status {
        case .connected: statusString = "connected"
        case .connecting: statusString = "connecting"
        case .disconnected: statusString = "disconnected"
        case .disconnecting: statusString = "disconnecting"
        case .invalid: statusString = "disconnected"  // Changed from "invalid" to "disconnected" for better UI handling
        case .reasserting: statusString = "connecting"  // Changed from "reasserting" to "connecting" for better UI mapping
        @unknown default: statusString = "disconnected"  // Default to disconnected for unknown states
        }

        print("Sending VPN status to Flutter: \(statusString)")
        eventSink?(["status": statusString])
    }

    // MARK: - Flutter Method Call Handler
    func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        self.flutterResult = result

        switch call.method {
        case "connect":
            connectVPN(result)
        case "disconnect":
            disconnectVPN(result)
        case "getVpnStatus":
            getVpnStatus(result)
        case "calculatePing":
            measurePing(result)
        case "getFlag":
            getFlag(result)
        case "startVPN":
            startVPN(call.arguments as? [String: Any], result)
        case "stopVPN":
            stopVPN(result)
        case "setAsnName":
            setAsnName(result)
        case "setTimezone":
            setTimezone(call.arguments as? [String: Any], result)
        case "getFlowLine":
            getFlowLine(call.arguments as? [String: Any], result)
        case "getCachedFlowLine":
            getCachedFlowLine(result)
        case "decodeAndVerifyFlowline":
            decodeAndVerifyFlowline(call.arguments as? [String: Any], result)
        case "setCacheDir":
            setCacheDir(call.arguments as? [String: Any], result)
        case "getSharedDirectory":
            result("\(getSharedDirectory())/defyx")
        case "setConnectionMethod":
            print("setConnectionMethod")
        case "startTunnel":
            startTunnel(call.arguments as? [String: Any], result)
        case "isTunnelRunning":
            isTunnelRunning(result)
        case "prepareVPN":
            prepareVPN(result)
        case "isVPNPrepared":
            isVPNPrepared(result)
        // The Control Center control (VpnControlShared.swift).
        case "takeTileAction":
            result(VpnControl.takeRequest())
        case "setTilePremium":
            let args = call.arguments as? [String: Any]
            VpnControl.setPremium(args?["premium"] as? Bool ?? false)
            result(nil)
        case "login":
            login(call.arguments as? [String: Any], result)
        case "loginByCode":
            loginByCode(call.arguments as? [String: Any], result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - VPN Management
    private func connectVPN(_ result: @escaping FlutterResult) {
        VpnService.shared.prepareVPN { prepareResult in
            switch prepareResult {
            case .success:
                DispatchQueue.main.async {
                    VpnService.shared.startVPN(port: 5000) { _ in
                        result(true)
                    }
                }
            case .failure(let error):
                print("❌ VPN Prepare failed: \(error)")
                result(false)
            }
        }
    }

    private func disconnectVPN(_ result: @escaping FlutterResult) {
        VpnService.shared.stopVPN { _ in
            DispatchQueue.main.async { result(true) }
        }
    }

    // MARK: - VPN Status
    private func getVpnStatus(_ result: @escaping FlutterResult) {
        if VpnService.shared.manager == nil {
            VpnService.shared.loadManager { success in
                if success {
                    self.returnCurrentVpnStatus(result)
                } else {
                    result("disconnected")
                }
            }
        } else {
            returnCurrentVpnStatus(result)
        }
    }

    private func returnCurrentVpnStatus(_ result: @escaping FlutterResult) {
        if let status = VpnService.shared.manager?.connection.status {
            var statusString = ""

            switch status {
            case .connected: statusString = "connected"
            case .connecting: statusString = "connecting"
            case .disconnected: statusString = "disconnected"
            case .disconnecting: statusString = "disconnecting"
            case .invalid: statusString = "disconnected"  // Changed from "invalid" to "disconnected"
            case .reasserting: statusString = "connecting"  // Changed from "reasserting" to "connecting"
            @unknown default: statusString = "disconnected"  // Default to disconnected
            }
            print("VPN STATUS IS: \(statusString)")
            result(statusString)
        } else {
            result("disconnected")
        }
    }

    // MARK: - VPN Status Delegate
    func vpnStatusDidChange(_ status: NEVPNStatus) {
        print("VPN status changed to: \(status)")
        sendVpnStatusToFlutter(status)
    }

    private func login(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let email = args["email"] as? String,
            let password = args["password"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }

        goQueue.async {
            let token = IosLogin(email, password)
            DispatchQueue.main.async { result(token) }
        }
    }

    private func loginByCode(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let code = args["code"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }

        goQueue.async {
            let token = IosLoginByCode(code)
            result(token) 
        }
        
    }

    

    private func getFlowLine(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let isTest = args["isTest"] as? String,
            let token = args["token"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Missing required parameters",
                    details: nil
                )
            )
            return
        }

        let isTestBool = Bool(isTest) ?? false

        self.goQueue.async {
            let flowline = IosGetFlowLine(isTestBool, token)
            DispatchQueue.main.async { result(flowline) }
        }
    }

    private func getCachedFlowLine(_ result: @escaping FlutterResult) {
        goQueue.async {
            let flowline = IosGetCachedFlowLine()
            DispatchQueue.main.async { result(flowline) }
        }
    }

    private func decodeAndVerifyFlowline(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let flowLine = args["flowLine"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Missing required parameters",
                    details: nil
                )
            )
            return
        }

        goQueue.async {
            let decodedFlowline = IosDecodeAndVerifyFlowline(flowLine)
            DispatchQueue.main.async { result(decodedFlowline) }
        }
    }

    private func setCacheDir(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let cacheDir = args["cacheDir"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Missing required parameters",
                    details: nil
                )
            )
            return
        }

        let cacheDirURL = URL(fileURLWithPath: cacheDir)
        do {
            try FileManager.default.createDirectory(
                at: cacheDirURL,
                withIntermediateDirectories: true,
                attributes: nil
            )
            os_log("Created cache directory")
        } catch {
            os_log("Failed to create cache directory: %@", error.localizedDescription)
        }

        goQueue.async {
            IosSetCacheDir(cacheDir)
            DispatchQueue.main.async { result(nil) }
        }
    }

    private func isTunnelRunning(_ result: @escaping FlutterResult) {
        if VpnService.shared.manager == nil {
            result(false)
        } else {
            if let status = VpnService.shared.manager?.connection.status {
                var statusBool = false
                switch status {
                case .connected: statusBool = true
                case .connecting: statusBool = true
                case .disconnected: statusBool = false
                case .disconnecting: statusBool = true
                case .invalid: statusBool = false
                case .reasserting: statusBool = true
                @unknown default: statusBool = false
                }
                result(statusBool)
            } else {
                result(false)
            }
        }
    }

    private func getIsTunnelRunning() -> Bool {
        guard let manager = VpnService.shared.manager else {
            return false
        }

        let status = manager.connection.status
        switch status {
        case .connected,
            .connecting,
            .disconnecting,
            .reasserting:
            return true

        case .disconnected,
            .invalid:
            return false

        @unknown default:
            return false
        }
    }

    private func prepareVPN(_ result: @escaping FlutterResult) {
        VpnService.shared.prepareVPN { prepareResult in
            switch prepareResult {
            case .success:
                result(true)
            case .failure(let error):
                print("VPN Prepare failed: \(error)")
                result(false)
            }
        }
    }

    private func getSharedDirectory() -> String {
        if let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.de.unboundtech.defyxvpn")
        {
            return groupURL.path
        }
        return "/dev/null"
    }

    // MARK: - Measure Ping
    private func measurePing(_ result: @escaping FlutterResult) {

        goQueue.async {
            let ping = IosMeasurePing()
            DispatchQueue.main.async { result(ping) }
        }

    }

    private func startVPN(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        let sharedDir = getSharedDirectory()
        let defyxDir = URL(fileURLWithPath: sharedDir).appendingPathComponent("defyx")
        let primaryPath = defyxDir.appendingPathComponent("primary")
        do {
            try FileManager.default.createDirectory(
                at: primaryPath, withIntermediateDirectories: true)
        } catch {
            os_log("❌ Failed to create primary directory: %@", error.localizedDescription)
            result(
                FlutterError(
                    code: "DIRECTORY_ERROR", message: "Failed to create directory",
                    details: error.localizedDescription))
            return
        }
        guard let args = arguments,
            let flowLine = args["flowLine"] as? String,
            let pattern = args["pattern"] as? String,
            let deepScan = args["deepScan"] as? String,
            let healthCheck = args["healthCheck"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }
        VpnService.shared.sendTunnelMessage([
            "command": "START_VPN", "cacheDir": defyxDir.path, "flowLine": flowLine, "pattern": pattern,"deepScan":deepScan,"healthCheck":healthCheck
        ]) {
            response in
            result(response)
        }
    }
    // The core stops before the tunnel goes down, and Flutter gets a single
    // reply once both are done. A tunnel that does not answer within a few
    // seconds is taken down anyway.
    private func stopVPN(_ result: @escaping FlutterResult) {
        var disconnecting = false
        let disconnect = {
            DispatchQueue.main.async {
                if disconnecting { return }
                disconnecting = true
                self.disconnectVPN(result)
            }
        }
        VpnService.shared.sendTunnelMessage(["command": "STOP_VPN"]) { _ in disconnect() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { disconnect() }
    }

    private func startTunnel(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        let message = [
            "command": "START_TUNNEL",
            "mode": arguments?["mode"] as? String ?? "off",
            "rules": arguments?["rules"] as? String ?? "[]",
            "apps": arguments?["apps"] as? String ?? "[]",
        ]
        VpnService.shared.sendTunnelMessage(message) { response in
            result(response == "TUNNEL_STARTED")
        }
    }
    // MARK: - Get Flag
    private func getFlag(_ result: @escaping FlutterResult) {

        goQueue.async {
            let flag = IosGetFlag()
            DispatchQueue.main.async { result(flag) }
        }
    }
    private func setAsnName(_ result: @escaping FlutterResult) {

        goQueue.async {
            IosSetAsnName()
            DispatchQueue.main.async { result("flowline") }
        }
    }
    private func setTimezone(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let timezone = args["timezone"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }
        let timezoneFloat = Float(timezone) ?? 0
        IosSetTimeZone(timezoneFloat)
    }

    private func isVPNPrepared(_ result: @escaping FlutterResult) {
        VpnService.shared.isVPNPrepared { prepareResult in
            switch prepareResult {
            case .success:
                result(true)
            case .failure(let error):
                print("❌ VPN is not Prepared: \(error)")
                result(false)
            }
        }
    }
}

class ProgressStreamHandlerIOS: NSObject, IosProgressListenerProtocol {
    private static let lock = NSLock()
    private static var pending: [String] = []
    private static var dropped = 0

    func onProgress(_ msg: String?) {
        let line = msg ?? ""
        Self.lock.lock()
        defer { Self.lock.unlock() }
        if Self.pending.count >= 2000 && !line.hasPrefix("Data: ") {
            Self.dropped += 1
        } else {
            Self.pending.append(line)
        }
    }

    static func take() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        var lines = pending
        if dropped > 0 {
            lines.insert(
                "[\(dropped) log lines dropped: the core logged faster than the app could take them]",
                at: 0)
        }
        pending = []
        dropped = 0
        return lines
    }
}

class CrashStreamHandlerIOS: NSObject, IosCrashListenerProtocol {
    func onCrash(_ functionName: String?, errorMessage: String?, stackTrace: String?) {
        // Store crash info in UserDefaults for main app to retrieve
        if let defaults = UserDefaults(suiteName: "group.de.unboundtech.defyxvpn") {
            var crashes = defaults.array(forKey: "go_crashes") as? [[String: String]] ?? []
            
            let crashInfo: [String: String] = [
                "functionName": functionName ?? "unknown",
                "errorMessage": errorMessage ?? "unknown",
                "stackTrace": stackTrace ?? "",
                "platform": "ios",
                "timestamp": ISO8601DateFormatter().string(from: Date())
            ]
            
            crashes.append(crashInfo)
            
            // Keep only last 100 crashes to avoid excessive storage
            if crashes.count > 100 {
                crashes = Array(crashes.suffix(100))
            }
            
            defaults.set(crashes, forKey: "go_crashes")
            defaults.synchronize()
            
            // Also log to console for debugging
            print("🔥 Go panic recovered: \(functionName ?? "unknown") - \(errorMessage ?? "unknown")")
        }
    }
}
