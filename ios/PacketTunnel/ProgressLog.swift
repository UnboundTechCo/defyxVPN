import Foundation

/// The progress log in the app group: "vpn_progress" holds the lines the
/// app has not read yet, each with a sequence number, and the app stores
/// the last number it read under "vpn_progress_read".
enum ProgressLog {
    static let batchDelay: DispatchTimeInterval = .milliseconds(250)
    private static let maxLines = 500
    private static let eventPrefix = "Data: "

    static func isEvent(_ line: String) -> Bool {
        line.hasPrefix(eventPrefix)
    }

    /// Adds the lines after the unread ones. Past the cap, the oldest lines
    /// that are not events give way first.
    static func append(_ newLines: [String]) {
        guard let defaults = UserDefaults(suiteName: "group.de.unboundtech.defyxvpn") else {
            return
        }
        let progress = defaults.dictionary(forKey: "vpn_progress")
        var seqs = progress?["seq"] as? [Int] ?? []
        var lines = progress?["lines"] as? [String] ?? []
        if seqs.count != lines.count {
            seqs = []
            lines = []
        }
        let read = defaults.integer(forKey: "vpn_progress_read")
        let unread = seqs.firstIndex { $0 > read } ?? seqs.count
        seqs.removeFirst(unread)
        lines.removeFirst(unread)
        var next = max(seqs.last ?? 0, read)
        for line in newLines {
            next += 1
            seqs.append(next)
            lines.append(line)
        }
        while lines.count > maxLines {
            let oldest = lines.firstIndex { !isEvent($0) } ?? 0
            seqs.remove(at: oldest)
            lines.remove(at: oldest)
        }
        defaults.set(["seq": seqs, "lines": lines], forKey: "vpn_progress")
        defaults.synchronize()
    }
}
