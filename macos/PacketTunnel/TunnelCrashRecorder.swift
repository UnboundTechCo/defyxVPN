import Foundation
import MacDXcore

/// Crashes inside the tunnel extension that nothing else sees: there is no
/// Crashlytics in the extension. Written to the app group's directory; the
/// app reports them on its next start (TunnelCrashLog in
/// lib/core/telemetry/crash/go_crash.dart). Go crashes have their own log.
///
/// - Uncaught Objective-C exceptions (a NetworkExtension or Foundation call
///   refusing what it was given).
/// - Swift runtime traps (a force unwrap of nil, an index out of range,
///   fatalError): SIGTRAP on arm64, SIGILL on Intel. Also SIGABRT.
///
/// The Go runtime, linked in as an archive, only claims SIGSEGV, SIGBUS,
/// SIGFPE, SIGPIPE and its preemption signal (sigInstallGoHandler in
/// runtime/signal_unix.go), so these handlers sit beside it, not in its way.
enum TunnelCrashRecorder {
    // All prepared in install(): a signal handler may only make
    // async-signal-safe calls, so it allocates nothing and touches no
    // Swift object that isn't ready.
    private static var path: UnsafeMutablePointer<CChar>?
    private static var frames: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
    private static var trapHeader: UnsafeMutablePointer<CChar>?
    private static var illegalHeader: UnsafeMutablePointer<CChar>?
    private static var abortHeader: UnsafeMutablePointer<CChar>?
    private static let frameCapacity: Int32 = 128

    static func install() {
        guard
            let dir = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.de.unboundtech.defyxvpn"
            )?.appendingPathComponent("defyx")
        else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        path = strdup(dir.appendingPathComponent("tunnel-exception.log").path)
        frames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(
            capacity: Int(frameCapacity))
        trapHeader = strdup("SIGTRAP: Swift runtime trap in the tunnel extension\n")
        illegalHeader = strdup("SIGILL: Swift runtime trap in the tunnel extension\n")
        abortHeader = strdup("SIGABRT: abort in the tunnel extension\n")

        NSSetUncaughtExceptionHandler { exception in
            guard let path = TunnelCrashRecorder.path else { return }
            let text =
                "\(exception.name.rawValue): \(exception.reason ?? "")\n"
                + exception.callStackSymbols.joined(separator: "\n") + "\n"
            // abort() follows, and its handler adds to this file.
            try? text.write(
                toFile: String(cString: path), atomically: true, encoding: .utf8)
        }

        for sig in [SIGTRAP, SIGILL, SIGABRT] {
            var action = sigaction()
            action.__sigaction_u.__sa_sigaction = { sig, _, _ in
                TunnelCrashRecorder.record(sig)
            }
            action.sa_flags = SA_SIGINFO
            sigemptyset(&action.sa_mask)
            sigaction(sig, &action, nil)
        }
    }

    private static func record(_ sig: Int32) {
        if let path, let frames {
            let fd = open(path, O_WRONLY | O_CREAT | O_APPEND, 0o644)
            if fd >= 0 {
                let header =
                    sig == SIGTRAP ? trapHeader : sig == SIGILL ? illegalHeader : abortHeader
                if let header {
                    _ = write(fd, header, strlen(header))
                }
                // Frames as "image address image + offset": symbolicate
                // with atos and the build's dSYM.
                let count = backtrace(frames, frameCapacity)
                backtrace_symbols_fd(frames, count, fd)
                close(fd)
            }
        }
        // The default action again. A trap re-runs its instruction once this
        // returns and ends the process as before, with Apple's crash report
        // still pointing at it; abort() raises again itself.
        signal(sig, SIG_DFL)
    }
}

class TunnelPanicListener: NSObject, MacosCrashListenerProtocol {
    func onCrash(_ functionName: String?, errorMessage: String?, stackTrace: String?) {
        AppleGoCrashQueue.record(functionName: functionName, stackTrace: stackTrace, source: "tunnel")
    }
}
