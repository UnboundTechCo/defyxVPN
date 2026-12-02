import AppIntents
import NetworkExtension
import SwiftUI
import WidgetKit

// The Control Center control, on iOS and macOS (macos/Runner.xcodeproj takes
// this file and Assets.xcassets from here). What a tap does is in
// ToggleVpnIntent (Runner/VpnControlShared.swift, built into the apps too).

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
                // The Defyx logo as a custom symbol (Assets.xcassets): controls
                // show only symbols, not ordinary images.
                Label("DefyxVPN", image: "defyx")
            }
            // Control Center draws control icons in one colour: white while
            // off, this while on. The app's green (AppColors, connected).
            .tint(Color(red: 0x21 / 255, green: 0xAD / 255, blue: 0x86 / 255))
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
