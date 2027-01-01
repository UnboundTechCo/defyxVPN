import Combine
import FlutterMacOS
import Foundation
import MacDXcore
import NetworkExtension
import os.log

// Mirrors ios/Runner/VPNPlugin.swift. The app runs its own copy of the core for
// everything that does not need the tunnel (flowline, ping, flag, login), and
// asks the packet tunnel extension to start and stop the VPN itself.
@available(macOS 11.0, *)
class VpnPlugin: VpnStatusDelegate {

    private var eventSink: FlutterEventSink?
    let goQueue = DispatchQueue(label: "go.runtime.queue", qos: .userInitiated)
    /// Why the last tunnel start failed, for the app's log; nil after one
    /// that worked. Main thread only.
    var lastTunnelError: String?

    init() {
        VpnService.shared.statusDelegate = self
        MacosSetProgressListener(ProgressStreamHandlerMacOS())
        MacosSetCrashCallback(CrashStreamHandlerMacOS())
    }

    // MARK: - Event Sink
    func setEventSink(_ sink: @escaping FlutterEventSink) {
        self.eventSink = sink

        // Load the manager first so Flutter starts from the real connection state.
        VpnService.shared.loadManager { success in
            let status = success ? VpnService.shared.manager?.connection.status : nil
            self.sendVpnStatusToFlutter(status ?? .disconnected)
        }
    }

    private func sendVpnStatusToFlutter(_ status: NEVPNStatus) {
        let statusString = Self.statusString(status)
        print("Sending VPN status to Flutter: \(statusString)")
        DispatchQueue.main.async { self.eventSink?(["status": statusString]) }
    }

    static func statusString(_ status: NEVPNStatus) -> String {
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
        // Flutter must be answered on the main thread, whichever thread the
        // work finishes on.
        let reply: FlutterResult = { value in
            if Thread.isMainThread {
                result(value)
            } else {
                DispatchQueue.main.async { result(value) }
            }
        }
        let args = call.arguments as? [String: Any]

        switch call.method {
        case "connect":
            connectVPN(reply)
        case "disconnect":
            disconnectVPN(reply)
        case "getVpnStatus":
            getVpnStatus(reply)
        case "calculatePing":
            measurePing(reply)
        case "getFlag":
            getFlag(reply)
        case "getSecurityReport":
            getSecurityReport(reply)
        case "getDataUse":
            reply(DataUseRuns()?.read())
        case "getLiveDataUse":
            getLiveDataUse(reply)
        case "startVPN":
            startVPN(args, reply)
        case "stopVPN":
            stopVPN(reply)
        case "nextStep", "previousStep", "nextConfig", "previousConfig":
            move(call.method, reply)
        case "setAsnName":
            setAsnName(reply)
        case "setTimezone":
            setTimezone(args, reply)
        case "getFlowLine":
            getFlowLine(args, reply)
        case "getCachedFlowLine":
            getCachedFlowLine(reply)
        case "decodeAndVerifyFlowline":
            decodeAndVerifyFlowline(args, reply)
        case "setCacheDir":
            setCacheDir(args, reply)
        case "getSharedDirectory":
            reply("\(getSharedDirectory())/defyx")
        case "setConnectionMethod":
            reply(nil)
        case "startTunnel":
            startTunnel(args, reply)
        case "getLastTunnelError":
            reply(lastTunnelError)
        case "isTunnelRunning":
            isTunnelRunning(reply)
        case "prepareVPN":
            prepareVPN(reply)
        case "isVPNPrepared":
            isVPNPrepared(reply)
        // The Control Center control (ios/Runner/VpnControlShared.swift).
        case "takeTileAction":
            reply(VpnControl.takeRequest())
        case "setTilePremium":
            VpnControl.setPremium(args?["premium"] as? Bool ?? false)
            reply(nil)
        case "login":
            login(args, reply)
        case "loginByCode":
            loginByCode(args, reply)
        default:
            reply(FlutterMethodNotImplemented)
        }
    }

    func invalidArguments(_ result: FlutterResult) {
        result(
            FlutterError(
                code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil))
    }

    // MARK: - VPN Management
    // Creates the VPN profile if needed, which asks the user once, then starts
    // the packet tunnel. The core itself is started later with startVPN.
    private func connectVPN(_ result: @escaping FlutterResult) {
        VpnService.shared.prepareVPN { prepareResult in
            switch prepareResult {
            case .success:
                DispatchQueue.main.async {
                    VpnService.shared.startVPN(port: 5000) { startResult in
                        if case .failure(let error) = startResult {
                            print("❌ VPN start failed: \(error)")
                            result(false)
                        } else {
                            result(true)
                        }
                    }
                }
            case .failure(let error):
                print("❌ VPN Prepare failed: \(error)")
                result(false)
            }
        }
    }

    func disconnectVPN(_ result: @escaping FlutterResult) {
        VpnService.shared.stopVPN { _ in result(true) }
    }


    // MARK: - VPN Status
    private func getVpnStatus(_ result: @escaping FlutterResult) {
        if VpnService.shared.manager == nil {
            VpnService.shared.loadManager { _ in self.returnCurrentVpnStatus(result) }
        } else {
            returnCurrentVpnStatus(result)
        }
    }

    private func returnCurrentVpnStatus(_ result: @escaping FlutterResult) {
        guard let status = VpnService.shared.manager?.connection.status else {
            result("disconnected")
            return
        }
        let statusString = Self.statusString(status)
        print("VPN STATUS IS: \(statusString)")
        result(statusString)
    }


    // MARK: - VPN Status Delegate
    func vpnStatusDidChange(_ status: NEVPNStatus) {
        print("VPN status changed to: \(status)")
        sendVpnStatusToFlutter(status)
    }
}
