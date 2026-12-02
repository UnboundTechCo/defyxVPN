import AppIntents
import SwiftUI
import WidgetKit

// The Control Center control. What a tap does is in ToggleVpnIntent
// (Runner/VpnControlShared.swift, built into the app too).

@main
struct DefyxControlsBundle: WidgetBundle {
    var body: some Widget {
        VpnControlWidget()
    }
}

struct VpnControlWidget: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: VpnControl.kind, provider: Provider()) { isOn in
            ControlWidgetToggle(isOn: isOn, action: ToggleVpnIntent()) {
                Label("DefyxVPN", systemImage: "lock.shield.fill")
            }
        }
        .displayName("DefyxVPN")
        .description("Connect or disconnect DefyxVPN.")
    }

    /// On while the tunnel is connected or connecting.
    struct Provider: ControlValueProvider {
        var previewValue: Bool { false }

        func currentValue() async throws -> Bool {
            guard let manager = try await VpnControl.tunnelManager() else { return false }
            return VpnControl.isOn(manager.connection.status)
        }
    }
}
