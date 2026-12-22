import Combine
import Foundation
import NetworkExtension

@available(iOS 14.2, *)
class VpnService {
    static let shared = VpnService()  // Singleton instance

    private var vpnManager: NETunnelProviderManager?
    private var vpnStatusCancellable: AnyCancellable?

    weak var statusDelegate: VpnStatusDelegate?

    private init() {}

    var manager: NETunnelProviderManager? {
        get { vpnManager }
        set { vpnManager = newValue }
    }

    func prepareVPN(completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                let managers = try await NETunnelProviderManager.loadAllFromPreferences()
                if managers.isEmpty {
                    vpnManager = NETunnelProviderManager()
                    try configureVPNManager(vpnManager!)
                    try await vpnManager?.saveToPreferences()
                } else {
                    vpnManager = managers.first
                    print("✅ VPN Manager found: \(vpnManager?.localizedDescription ?? "Unknown")")
                }

                try await vpnManager?.loadFromPreferences()
                observeVPNStatus(vpnManager!)
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func isVPNPrepared(completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                let managers = try await NETunnelProviderManager.loadAllFromPreferences()
                if !managers.isEmpty {
                    vpnManager = managers.first
                    print("✅ VPN Manager found: \(vpnManager?.localizedDescription ?? "Unknown")")
                    try await vpnManager?.loadFromPreferences()
                    observeVPNStatus(vpnManager!)
                    completion(.success(()))
                    return
                }
                completion(.failure(NSError(domain: "DefyxVPN", code: 0, userInfo: [NSLocalizedDescriptionKey: "VPN Manager not initialized"])))


           
            } catch {
                completion(.failure(error))
            }
        }
    }

    private func configureVPNManager(_ manager: NETunnelProviderManager) throws {
        manager.localizedDescription = "DefyxVPN"

        let protocolConfig = NETunnelProviderProtocol()
        protocolConfig.providerBundleIdentifier = "de.unboundtech.defyxvpn.PacketTunnel"
        protocolConfig.serverAddress = "localhost"

        let configData: [String: Any] = [
            "address": "127.0.0.1",
            "port": 5000,
        ]

        if let data = try? JSONSerialization.data(withJSONObject: configData) {
            protocolConfig.providerConfiguration = ["config": data]
        }

        protocolConfig.excludeLocalNetworks = true
        manager.protocolConfiguration = protocolConfig
        manager.isEnabled = true
        manager.isOnDemandEnabled = false
        manager.onDemandRules = []
    }

    func startVPN(port: Int32, completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                guard let manager = vpnManager else {
                    throw NSError(
                        domain: "DefyxVPN", code: 0,
                        userInfo: [NSLocalizedDescriptionKey: "VPN Manager not initialized"])
                }

                try configureVPNManager(manager)
                try await manager.saveToPreferences()
                try await Task.sleep(nanoseconds: 1_000_000_000)  // 1 second delay

                try await manager.loadFromPreferences()

                if manager.connection.status == .connected
                    || manager.connection.status == .connecting
                {
                    manager.connection.stopVPNTunnel()
                    print("🔄 VPN disconnected before reconnecting.")
                    // Starting while the old tunnel still stops fails, or
                    // leaves the new one to be torn down with the old.
                    await waitUntilStopped(manager.connection)
                }

                let options: [String: NSObject] = [
                    "port": NSNumber(value: port),
                    "address": "127.0.0.1" as NSString,
                ]

                try manager.connection.startVPNTunnel(options: options)
                print("✅ Starting VPN connection")
                completion(.success(()))
            } catch {
                print("❌ Start VPN error: \(error)")
                completion(.failure(error))
            }
        }
    }

    func stopVPN(completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                guard let manager = vpnManager else {
                    throw NSError(
                        domain: "DefyxVPN", code: 0,
                        userInfo: [NSLocalizedDescriptionKey: "VPN Manager not initialized"])
                }
                try await manager.loadFromPreferences()

                if manager.connection.status == .connected
                    || manager.connection.status == .connecting
                {
                    manager.connection.stopVPNTunnel()
                    print("🛑 VPN stopped")
                    completion(.success(()))
                } else {
                    print(
                        "ℹ️ VPN is already stopped. Current status: \(manager.connection.status.rawValue)"
                    )
                    completion(.success(()))
                }
            } catch {
                print("❌ Stop VPN error: \(error)")
                completion(.failure(error))
            }
        }
    }

    private func observeVPNStatus(_ manager: NETunnelProviderManager) {
        vpnStatusCancellable?.cancel()

        vpnStatusCancellable = NotificationCenter.default.publisher(
            for: .NEVPNStatusDidChange, object: manager.connection
        )
        .sink { [weak self] _ in
            guard let self = self else { return }
            let status = manager.connection.status
            self.logStatus(status)
            self.statusDelegate?.vpnStatusDidChange(status)
            VpnControl.reload()
        }
    }

    func loadManager(completion: @escaping (Bool) -> Void) {
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
            if let error = error {
                print("❌ Failed to load managers: \(error.localizedDescription)")
                completion(false)
                return
            }

            if let managers = managers, !managers.isEmpty {
                self.vpnManager = managers.first
                print("✅ Loaded existing VPN manager")
                // Set up the status observer for this manager
                if let manager = self.vpnManager {
                    self.observeVPNStatus(manager)
                }
                completion(true)
            } else {
                print("⚠️ No existing VPN manager found")
                completion(false)
            }
        }
    }
}
