import FlutterMacOS
import Foundation
import NetworkExtension
import os.log

/// Calls that go to the tunnel extension, where the connecting core runs,
/// and the VPN profile they need.
@available(macOS 11.0, *)
extension VpnPlugin {
    func prepareVPN(_ result: @escaping FlutterResult) {
        VpnService.shared.prepareVPN { prepareResult in
            if case .failure(let error) = prepareResult {
                print("❌ VPN Prepare failed: \(error)")
                result(false)
            } else {
                result(true)
            }
        }
    }

    func isVPNPrepared(_ result: @escaping FlutterResult) {
        VpnService.shared.isVPNPrepared { prepareResult in
            if case .failure(let error) = prepareResult {
                print("❌ VPN is not Prepared: \(error)")
                result(false)
            } else {
                result(true)
            }
        }
    }
    func isTunnelRunning(_ result: @escaping FlutterResult) {
        switch VpnService.shared.manager?.connection.status {
        case .connected?, .connecting?, .disconnecting?, .reasserting?: result(true)
        default: result(false)
        }
    }

    // MARK: - Tunnel commands
    func startVPN(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        let defyxDir = URL(fileURLWithPath: getSharedDirectory()).appendingPathComponent("defyx")
        do {
            try FileManager.default.createDirectory(
                at: defyxDir.appendingPathComponent("primary"), withIntermediateDirectories: true)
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
            invalidArguments(result)
            return
        }
        VpnService.shared.sendTunnelMessage([
            "command": "START_VPN",
            "cacheDir": defyxDir.path,
            "flowLine": flowLine,
            "pattern": pattern,
            "deepScan": deepScan,
        ]) { response in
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
            result(response == "MOVE_STARTED")
        }
    }

    // The core that connected runs in the extension; no answer reads as nothing measured.
    func getSecurityReport(_ result: @escaping FlutterResult) {
        VpnService.shared.sendTunnelMessage(["command": "GET_SECURITY_REPORT"]) { result($0) }
    }

    /// What the kept runs have only once a minute, straight from the tunnel.
    func getLiveDataUse(_ result: @escaping FlutterResult) {
        VpnService.shared.sendTunnelMessage(["command": "GET_DATA_USE"]) { result($0) }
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

    func getSharedDirectory() -> String {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)?.path
            ?? "/dev/null"
    }
}

private let appGroup = "group.de.unboundtech.defyxvpn"
