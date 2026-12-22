import Foundation
import MacDXcore

class ProgressStreamHandlerMacOS: NSObject, MacosProgressListenerProtocol {
    private static let lock = NSLock()
    private static var pending: [String] = []
    private static var dropped = 0

    func onProgress(_ msg: String?) {
        let line = msg ?? ""
        Self.lock.lock()
        defer { Self.lock.unlock() }
        if Self.pending.count >= 2000 && !line.hasPrefix("Data: ") {
            Self.dropped += 1
        } else {
            Self.pending.append(line)
        }
    }

    static func take() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        var lines = pending
        if dropped > 0 {
            lines.insert(
                "[\(dropped) log lines dropped: the core logged faster than the app could take them]",
                at: 0)
        }
        pending = []
        dropped = 0
        return lines
    }
}

class CrashStreamHandlerMacOS: NSObject, MacosCrashListenerProtocol {
    func onCrash(_ functionName: String?, errorMessage: String?, stackTrace: String?) {
        AppleGoCrashQueue.record(functionName: functionName, stackTrace: stackTrace, source: "dxcore")
    }
}
