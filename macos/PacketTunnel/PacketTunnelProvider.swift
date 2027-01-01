import MacDXcore
import NetworkExtension
import WidgetKit
import os.log

// Mirrors ios/PacketTunnel/PacketTunnelProvider.swift: the same tunnel
// addresses, the same commands from the app, and the same replies.
class PacketTunnelProvider: NEPacketTunnelProvider {

    private let tunnelAddress = "172.18.0.1"
    private let tunnelMask = "255.255.255.252"
    private let tunnelAddress6 = "fdfe:dcba:9876::1"
    private let tunnelPrefix6: NSNumber = 126
    private let tunnelDns = "172.18.0.2"
    private lazy var tunnelMtu = TunnelMtu.agree()

    private var appliedSettings: NEPacketTunnelNetworkSettings?
    private let progress = ProgressStreamHandler()
    private let dataUse = DataUseKeeper(count: MacosDataUse)
    private var networkWatch: NetworkWatch?
    private lazy var commands = TunnelCommands { [weak self] done in
        guard let self else { return done() }
        self.clearDnsCache(completion: done)
    }

    override init() {
        super.init()
        TunnelCrashRecorder.install()
        MacosSetProgressListener(progress)
        MacosSetCrashCallback(TunnelPanicListener())
    }

    override func startTunnel(
        options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void
    ) {
        os_log("Starting sing-box tunnel...")
        networkWatch = NetworkWatch()
        dataUse.start()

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
    // System Settings, or when macOS stops it.
    private static func reloadControl() {
        if #available(macOS 26.0, *) {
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

    // Re-applying the settings makes the system drop the DNS answers it cached
    // before the core took over.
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
        networkWatch = nil
        // After the commands already queued, so a start still running can't
        // bring the core back up once it has stopped.
        commands.lifecycle.async { [dataUse, progress] in
            MacosStopTunnel()
            _ = MacosStopVPN()
            dataUse.stop()
            progress.flush()
            os_log("Tunnel stopped successfully.")
            completionHandler()
            Self.reloadControl()
        }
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
        commands.handle(dict, completion: completionHandler)
    }

    override func sleep(completionHandler: @escaping () -> Void) {
        os_log("😴 Tunnel going to sleep...")
        completionHandler()
    }

    override func wake() {
        os_log("🔄 Tunnel waking up...")
    }
}
