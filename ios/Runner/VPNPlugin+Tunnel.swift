import Flutter
import Foundation
import NetworkExtension
import os.log

/// Calls that go to the tunnel extension, where the connecting core runs,
/// and the VPN profile they need.
@available(iOS 14.2, *)
extension VpnPlugin {

    func startVPN(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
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
            let deepScan = args["deepScan"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }
        VpnService.shared.sendTunnelMessage([
            "command": "START_VPN", "cacheDir": defyxDir.path, "flowLine": flowLine, "pattern": pattern, "deepScan": deepScan,
        ]) {
            response in
            result(response)
        }
    }

    // The core stops before the tunnel goes down, and Flutter gets a single
    // reply once both are done. A tunnel that does not answer within a few
    // seconds is taken down anyway.
    func stopVPN(_ result: @escaping FlutterResult) {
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

    func move(_ method: String, _ result: @escaping FlutterResult) {
        VpnService.shared.sendTunnelMessage(["command": "MOVE", "move": method]) { response in
            DispatchQueue.main.async { result(response == "MOVE_STARTED") }
        }
    }

    func startTunnel(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        let message = [
            "command": "START_TUNNEL",
            "mode": arguments?["mode"] as? String ?? "off",
            "rules": arguments?["rules"] as? String ?? "[]",
            "apps": arguments?["apps"] as? String ?? "[]",
        ]
        VpnService.shared.askTunnel(message) { reply in
            DispatchQueue.main.async {
                self.lastTunnelError = Self.tunnelError(reply)
                result(self.lastTunnelError == nil)
            }
        }
    }

    static func tunnelError(_ reply: TunnelReply) -> String? {
        switch reply {
        case .answer("TUNNEL_STARTED"): return nil
        case .answer("TUNNEL_ERROR"): return "the core could not build the tunnel"
        case .answer(let other): return "unexpected reply from the tunnel extension: \(other)"
        case .failed(let reason): return reason
        }
    }

    // MARK: - Security Report
    // The core that connected runs in the tunnel extension, so it is asked
    // there. No answer (an older extension) reads as nothing measured.
    func getSecurityReport(_ result: @escaping FlutterResult) {
        VpnService.shared.sendTunnelMessage(["command": "GET_SECURITY_REPORT"]) { response in
            DispatchQueue.main.async { result(response) }
        }
    }

    /// What the kept runs have only once a minute, straight from the tunnel.
    func getLiveDataUse(_ result: @escaping FlutterResult) {
        VpnService.shared.sendTunnelMessage(["command": "GET_DATA_USE"]) { response in
            DispatchQueue.main.async { result(response) }
        }
    }

    func isTunnelRunning(_ result: @escaping FlutterResult) {
        result(getIsTunnelRunning())
    }

    func getIsTunnelRunning() -> Bool {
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

    func prepareVPN(_ result: @escaping FlutterResult) {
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

    func isVPNPrepared(_ result: @escaping FlutterResult) {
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

    func getSharedDirectory() -> String {
        if let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.de.unboundtech.defyxvpn")
        {
            return groupURL.path
        }
        return "/dev/null"
    }
}
