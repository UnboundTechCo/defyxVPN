import Foundation
import MacDXcore
import Network

// Mirrors ios/PacketTunnel/NetworkWatch.swift.

/// Tells the core when the device moves to another network, so it lets go of
/// the connections the old one carried and doesn't count them as cut. Only
/// the kind of link is passed, by the names DeviceState (Dart) uses at a
/// connect: "wifi", "ethernet", "cellular", "" for any other kind, or "none"
/// without a network.
///
/// Watches from its creation until it is released: one per tunnel start.
final class NetworkWatch {
    private let monitor = NWPathMonitor()
    /// The link last seen, nil until the first path: the link the device was
    /// on when the tunnel started, which is no change.
    private var current: NetworkLink?

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let link = NetworkLink(path) else { return }
            self?.moved(to: link)
        }
        monitor.start(
            queue: DispatchQueue(label: "de.unboundtech.defyxvpn.network", qos: .utility))
    }

    deinit {
        monitor.cancel()
    }

    // A path also updates when only its details change (a new address, a
    // lease), so the same link again is no change.
    private func moved(to link: NetworkLink) {
        let before = current
        current = link
        if let before, before != link { MacosNetworkChanged(link.kind) }
    }
}

/// The link a path runs over: the first real interface, and its kind. The
/// tunnel's own interface can be in the path too, and is no link.
private struct NetworkLink: Equatable {
    let interface: String?
    let kind: String

    /// Nil while a path only might come up, which says nothing yet.
    init?(_ path: NWPath) {
        switch path.status {
        case .satisfied:
            interface = path.availableInterfaces.first { Self.isReal($0.type) }?.name
            kind = Self.kinds.first { path.usesInterfaceType($0.type) }?.name ?? ""
        case .unsatisfied:
            interface = nil
            kind = "none"
        default:
            return nil
        }
    }

    private static func isReal(_ type: NWInterface.InterfaceType) -> Bool {
        type != .other && type != .loopback
    }

    /// In the order DeviceState looks for them.
    private static let kinds: [(type: NWInterface.InterfaceType, name: String)] = [
        (.wifi, "wifi"), (.wiredEthernet, "ethernet"), (.cellular, "cellular"),
    ]
}
