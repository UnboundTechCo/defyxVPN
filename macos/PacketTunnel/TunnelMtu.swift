import MacDXcore

// The MTU of the tun: the size of the packets between the system and the core.
// Bigger packets mean fewer of them, so less CPU per byte. The core must use
// the same value, so it takes it first; if it can't, the tun keeps the size
// the core assumes on its own.
// 4064 is the most the tun of a Network Extension takes.
enum TunnelMtu {
    private static let preferred = 4064
    private static let coreDefault = 1500

    static func agree() -> Int {
        MacosSetTunnelMTU(preferred) ? preferred : coreDefault
    }
}
