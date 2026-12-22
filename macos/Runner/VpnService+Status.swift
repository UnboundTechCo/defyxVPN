import Foundation
import NetworkExtension

@available(macOS 11.0, *)
extension VpnService {
    /// How long a restart waits for the old tunnel to stop.
    static let stopWait: TimeInterval = 10

    func waitUntilStopped(_ connection: NEVPNConnection) async {
        let deadline = Date().addingTimeInterval(Self.stopWait)
        while Date() < deadline {
            switch connection.status {
            case .disconnected, .invalid:
                return
            default:
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        print("⚠️ The old tunnel did not stop in time")
    }

    func logStatus(_ status: NEVPNStatus) {
        switch status {
        case .connected:
            print("✅ VPN Connected")
        case .disconnected:
            print("🛑 VPN Disconnected")
        case .connecting:
            print("⏳ VPN Connecting...")
        case .disconnecting:
            print("🔄 VPN Disconnecting...")
        case .reasserting:
            print("🔄 VPN Reasserting...")
        case .invalid:
            print("⚠️ VPN Status Invalid")
        @unknown default:
            print("❓ VPN Unknown Status: \(status.rawValue)")
        }
    }
}
