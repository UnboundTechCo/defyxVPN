import Foundation
import MacDXcore

/// Hands the core's progress lines to the app through the app group
/// (read by the app's progress timer in AppDelegate.swift).
///
/// Lines are written in batches: writing each one on its own costs a full
/// read and rewrite of the shared log, many times a second while the core
/// connects. Event lines ("Data: …") are written at once, as the app acts
/// on them.
final class ProgressStreamHandler: NSObject, MacosProgressListenerProtocol {
    private let queue = DispatchQueue(label: "de.unboundtech.defyxvpn.progress")
    private var pending: [String] = []
    private var writeScheduled = false

    func onProgress(_ msg: String?) {
        let line = msg ?? ""
        queue.async { [self] in
            pending.append(line)
            if ProgressLog.isEvent(line) {
                write()
            } else if !writeScheduled {
                writeScheduled = true
                queue.asyncAfter(deadline: .now() + ProgressLog.batchDelay) { [self] in
                    write()
                }
            }
        }
    }

    /// Writes the lines still waiting, before the extension stops.
    func flush() {
        queue.sync { write() }
    }

    private func write() {
        writeScheduled = false
        guard !pending.isEmpty else { return }
        ProgressLog.append(pending)
        pending.removeAll()
    }
}
