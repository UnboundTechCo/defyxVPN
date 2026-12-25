import Foundation
import NetworkExtension

/// What came back from a message to the tunnel extension: its answer, or
/// why there was none.
enum TunnelReply {
    case answer(String)
    case failed(String)

    var answer: String? {
        if case .answer(let text) = self { return text }
        return nil
    }
}

@available(macOS 11.0, *)
extension VpnService {
    func sendTunnelMessage(_ messageDict: [String: String], completion: ((String?) -> Void)? = nil) {
        askTunnel(messageDict) { reply in completion?(reply.answer) }
    }

    /// Sends a message to the tunnel extension and says why, when no answer
    /// came.
    func askTunnel(_ messageDict: [String: String], completion: @escaping (TunnelReply) -> Void) {
        guard let manager = manager else {
            print("❌ VPN Manager is not initialized")
            completion(.failed("the VPN profile is not loaded"))
            return
        }

        Task {
            do {
                try await manager.loadFromPreferences()

                guard let session = manager.connection as? NETunnelProviderSession else {
                    print("❌ Invalid VPN connection")
                    completion(.failed("the VPN connection is not a tunnel"))
                    return
                }

                guard let data = try? JSONSerialization.data(withJSONObject: messageDict) else {
                    print("❌ Failed to encode message")
                    completion(.failed("the message to the tunnel could not be encoded"))
                    return
                }

                try session.sendProviderMessage(data) { responseData in
                    if let responseData = responseData,
                        let responseString = String(data: responseData, encoding: .utf8)
                    {
                        completion(.answer(responseString))
                    } else {
                        print("❌ No response or invalid response")
                        let status = VpnPlugin.statusString(session.status)
                        completion(.failed("no reply from the tunnel extension (VPN \(status))"))
                    }
                }
            } catch {
                print("❌ Error sending tunnel message: \(error)")
                completion(.failed("the tunnel extension could not be reached: \(error.localizedDescription)"))
            }
        }
    }
}

@available(macOS 11.0, *)
protocol VpnStatusDelegate: AnyObject {
    func vpnStatusDidChange(_ status: NEVPNStatus)
}
