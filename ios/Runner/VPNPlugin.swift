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
    let goQueue = DispatchQueue(label: "go.runtime.queue", qos: .userInitiated)
    /// Why the last tunnel start failed, for the app's log; nil after one
    /// that worked. Main thread only.
    var lastTunnelError: String?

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
        let statusString = Self.statusName(status)
        print("Sending VPN status to Flutter: \(statusString)")
        eventSink?(["status": statusString])
    }

    /// The status as Flutter knows it: an invalid profile reads as
    /// disconnected and a reasserting tunnel as connecting.
    static func statusName(_ status: NEVPNStatus) -> String {
        switch status {
        case .connected: return "connected"
        case .connecting, .reasserting: return "connecting"
        case .disconnecting: return "disconnecting"
        case .disconnected, .invalid: return "disconnected"
        @unknown default: return "disconnected"
        }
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
        case "getSecurityReport":
            getSecurityReport(result)
        case "getDataUse":
            result(DataUseRuns()?.read())
        case "getLiveDataUse":
            getLiveDataUse(result)
        case "startVPN":
            startVPN(call.arguments as? [String: Any], result)
        case "stopVPN":
            stopVPN(result)
        case "nextStep", "previousStep", "nextConfig", "previousConfig":
            move(call.method, result)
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
        case "getLastTunnelError":
            result(lastTunnelError)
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

    func disconnectVPN(_ result: @escaping FlutterResult) {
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
            let statusString = Self.statusName(status)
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
}
