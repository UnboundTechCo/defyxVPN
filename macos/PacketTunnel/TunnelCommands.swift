import Foundation
import MacDXcore
import os.log

/// Runs the app's commands for the core away from the queue NetworkExtension
/// hands messages in on. A slow core call there held up every message after
/// it, and the app gave up waiting.
///
/// Commands that start, stop or move the connection run one at a time, in
/// the order they came. Commands that only look something up run on their
/// own queue, beside them.
final class TunnelCommands {
    /// How long a tunnel start waits for the system to drop its DNS cache
    /// before the next command runs.
    private static let dnsCacheWait: DispatchTimeInterval = .seconds(5)

    let lifecycle = DispatchQueue(
        label: "de.unboundtech.defyxvpn.lifecycle", qos: .userInitiated)
    private let lookups = DispatchQueue(
        label: "de.unboundtech.defyxvpn.lookups", qos: .userInitiated)
    private let dropDnsCache: (@escaping () -> Void) -> Void

    init(dropDnsCache: @escaping (@escaping () -> Void) -> Void) {
        self.dropDnsCache = dropDnsCache
    }

    func handle(_ dict: [String: String], completion: ((Data?) -> Void)?) {
        let command = dict["command"] ?? ""
        let reply: (String?) -> Void = { completion?($0.map { Data($0.utf8) }) }
        switch command {
        case "START_TUNNEL", "START_VPN", "STOP_VPN", "MOVE", "SET_CACHE_DIR",
            "SET_TIMEZONE":
            lifecycle.async { reply(self.lifecycleReply(command, dict)) }
        case "MEASURE_PING", "GET_FLOW_LINE", "GET_CACHED_FLOW_LINE", "DECODE_VERIFY_FLOWLINE",
            "SET_ASN_NAME":
            lookups.async { reply(Self.lookupReply(command, dict)) }
        case "GET_FLAG", "GET_SECURITY_REPORT", "GET_DATA_USE":
            CoreReplies.reply(to: command) { reply($0) }
        default:
            os_log("⚠️ Unknown command received.")
            reply(nil)
        }
    }

    private func lifecycleReply(_ command: String, _ dict: [String: String]) -> String? {
        switch command {
        case "START_TUNNEL":
            return startTunnel(dict)
        case "START_VPN":
            MacosStartVPN(
                dict["cacheDir"] ?? "",
                dict["flowLine"] ?? "",
                dict["pattern"] ?? "",
                Bool(dict["deepScan"] ?? "false") ?? false,
                // The last argument, healthCheck, is ignored by the core, which never
                // reconnects on its own.
                false)
            return "VPN started successfully"
        case "STOP_VPN":
            _ = MacosStopVPN()
            return "VPN_STOPPED"
        case "MOVE":
            return CoreMoves.start(dict["move"] ?? "")
        case "SET_CACHE_DIR":
            MacosSetCacheDir(dict["cacheDir"] ?? "")
            return "true"
        case "SET_TIMEZONE":
            let timezone = Float(dict["timezone"] ?? "0.0") ?? 0
            if MacosSetTimeZone(timezone) {
                os_log("local time zone set successfully")
                return "LOCAL_TIMEZONE_SET"
            }
            os_log("Failed to set local time zone")
            return "LOCAL_TIMEZONE_ERROR: false"
        default:
            return nil
        }
    }

    private func startTunnel(_ dict: [String: String]) -> String {
        MacosSetSplitTunnel(dict["mode"] ?? "off", dict["rules"] ?? "[]", dict["apps"] ?? "[]")
        // 0 lets the core find the tunnel's file descriptor itself, as on iOS.
        guard MacosStartTunnel(0) else {
            os_log("Tunnel: TUNNEL_ERROR")
            return "TUNNEL_ERROR"
        }
        os_log("Tunnel: TUNNEL_STARTED")
        // The settings are applied on NetworkExtension's own queue, so waiting
        // here only keeps the next command from overlapping the reassert.
        let dropped = DispatchSemaphore(value: 0)
        dropDnsCache { dropped.signal() }
        if dropped.wait(timeout: .now() + Self.dnsCacheWait) == .timedOut {
            os_log("System dns cache not dropped in time")
        }
        return "TUNNEL_STARTED"
    }

    private static func lookupReply(_ command: String, _ dict: [String: String]) -> String? {
        switch command {
        case "MEASURE_PING":
            return String(describing: MacosMeasurePing())
        case "GET_FLOW_LINE":
            let isTest = Bool(dict["isTest"] ?? "false") ?? false
            return MacosGetFlowLine(isTest, dict["token"] ?? "")
        case "GET_CACHED_FLOW_LINE":
            return MacosGetCachedFlowLine()
        case "DECODE_VERIFY_FLOWLINE":
            // The macOS core exports this one with a doubled prefix.
            return MacosMacosDecodeAndVerifyFlowline(dict["flowLine"] ?? "")
        case "SET_ASN_NAME":
            MacosSetAsnName()
            return "ASN_NAME_SET"
        default:
            return nil
        }
    }
}
