import AppIntents
import Foundation
import NetworkExtension
import WidgetKit

// Built into the iOS and macOS apps and their DefyxControls extensions, the
// Control Center control (macos/Runner.xcodeproj takes this file from here).
//
// Connecting from the control opens the app, which connects as a tap on the
// connect button would. Disconnecting opens it too, for the ad shown there,
// except for premium users (no ads): their control stops the tunnel without
// opening the app. The app tells the control who is premium and picks up
// what the control asked for (VPNPlugin: setTilePremium, takeTileAction).

enum VpnControl {
    /// The control's kind, for reloading it.
    static let kind = "de.unboundtech.defyxvpn.vpn"
    static let tunnelBundleId = "de.unboundtech.defyxvpn.PacketTunnel"

    private static let appGroup = "group.de.unboundtech.defyxvpn"
    private static let premiumKey = "vpn_control_premium"
    private static let requestKey = "vpn_control_request"
    private static let requestTimeKey = "vpn_control_request_at"
    /// A request the app hasn't picked up by then is dropped, so a later
    /// launch doesn't act on it.
    private static let requestLifetime: TimeInterval = 60

    private static var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }

    static var isPremium: Bool { defaults?.bool(forKey: premiumKey) ?? false }

    static func setPremium(_ premium: Bool) {
        defaults?.set(premium, forKey: premiumKey)
    }

    /// Told across processes when the control leaves a request. An app that
    /// is already in front does not come back to it, so it would not look:
    /// on the Mac, opening Control Center leaves the app in front. Prefixed
    /// with the app group, which the Mac sandbox requires.
    private static let requestNotification = "group.de.unboundtech.defyxvpn.vpn-control-request"
    private static var onRequest: (() -> Void)?

    /// Leaves "connect" or "disconnect" for the app, before it opens.
    static func leaveRequest(_ action: String) {
        defaults?.set(action, forKey: requestKey)
        defaults?.set(Date().timeIntervalSince1970, forKey: requestTimeKey)
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(requestNotification as CFString), nil, nil, true)
    }

    /// The app: calls handler on the main queue whenever the control leaves
    /// a request. A later call replaces the handler (a new Flutter engine).
    static func observeRequests(_ handler: @escaping () -> Void) {
        let first = onRequest == nil
        onRequest = handler
        guard first else { return }
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(), nil,
            { _, _, _, _, _ in DispatchQueue.main.async { VpnControl.onRequest?() } },
            requestNotification as CFString, nil, .deliverImmediately)
    }

    /// The control's request, once; nil when there is none or it is stale.
    static func takeRequest() -> String? {
        guard let defaults, let action = defaults.string(forKey: requestKey) else { return nil }
        let at = defaults.double(forKey: requestTimeKey)
        defaults.removeObject(forKey: requestKey)
        defaults.removeObject(forKey: requestTimeKey)
        return Date().timeIntervalSince1970 - at < requestLifetime ? action : nil
    }

    /// Asks Control Center to show the VPN's state again.
    static func reload() {
        if #available(iOS 18.0, macOS 26.0, *) {
            ControlCenter.shared.reloadControls(ofKind: kind)
        }
    }

    /// The app's tunnel configurations. Usually one, but a Mac that ran other
    /// builds of the app (the App Store one, development ones) has one from
    /// each, and only one of them is in use.
    static func tunnelManagers() async throws -> [NETunnelProviderManager] {
        try await NETunnelProviderManager.loadAllFromPreferences().filter {
            ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier
                == tunnelBundleId
        }
    }

    /// Connected, or on the way there.
    static func isOn(_ status: NEVPNStatus) -> Bool {
        switch status {
        case .connected, .connecting, .reasserting: return true
        default: return false
        }
    }

    /// Whether any of the app's tunnels is up. False when they can't be read.
    static func isTunnelOn() async -> Bool {
        guard let managers = try? await tunnelManagers() else { return false }
        return managers.contains { isOn($0.connection.status) }
    }

    /// Stops the tunnels that are up, which stops the core with them
    /// (PacketTunnelProvider), as turning the VPN off in Settings does. False
    /// when the configurations can't be read here.
    static func stopTunnel() async -> Bool {
        guard let managers = try? await tunnelManagers() else { return false }
        for manager in managers where isOn(manager.connection.status) {
            manager.connection.stopVPNTunnel()
        }
        return true
    }
}

/// The control's action: decides when tapped whether the app has to open.
@available(iOS 18.2, macOS 26.0, *)
struct ToggleVpnIntent: SetValueIntent {
    static let title: LocalizedStringResource = "Turn DefyxVPN on or off"
    static let isDiscoverable = false
    // Nothing changes from the Lock Screen without unlocking first.
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    /// iOS 26 and later decide here whether to open the app.
    @available(iOS 26.0, macOS 26.0, *)
    static var supportedModes: IntentModes { [.background, .foreground(.dynamic)] }

    @Parameter(title: "On")
    var value: Bool

    init() {}

    // OpensIntent must be declared for the hand-off below: AppIntents checks
    // the result against this signature at run time and stops the app
    // ("Did not declare OpensIntent but provided one").
    func perform() async throws -> some IntentResult & OpensIntent {
        if !value, VpnControl.isPremium, await VpnControl.stopTunnel() {
            VpnControl.reload()
            return .result()
        }

        // Left before the app opens, so it's there when the app looks.
        VpnControl.leaveRequest(value ? "connect" : "disconnect")
        // The type already requires macOS 26, so only iOS needs checking.
        if #available(iOS 26.0, *) {
            try await continueInForeground(alwaysConfirm: false)
            return .result()
        }
        return .result(opensIntent: OpenDefyxIntent())
    }
}

/// Opens the app, where the request the control left is carried out.
@available(iOS 18.2, macOS 26.0, *)
struct OpenDefyxIntent: AppIntent {
    static let title: LocalizedStringResource = "Open DefyxVPN"
    static let isDiscoverable = false
    static let openAppWhenRun = true

    init() {}

    func perform() async throws -> some IntentResult {
        .result()
    }
}
