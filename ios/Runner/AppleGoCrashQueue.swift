import Foundation

/// Shared by the app and its packet tunnel. Each writer owns a separate file
/// per event, so the app can consume reports while the extension writes them.
enum AppleGoCrashQueue {
    private static let group = "group.de.unboundtech.defyxvpn"
    private static let lock = NSLock()
    private static let limit = 48

    static func record(functionName: String?, stackTrace: String?, source: String) {
        lock.lock()
        defer { lock.unlock() }
        do {
            try write([
                "functionName": String((functionName ?? "").prefix(120)),
                "stackTrace": String((stackTrace ?? "").prefix(48_000)),
                "source": source,
            ])
        } catch {
            NSLog("Could not save DXcore panic")
        }
    }

    /// Keep reports left in app-group defaults by earlier app versions.
    static func migrate() {
        guard let defaults = UserDefaults(suiteName: group),
              let crashes = defaults.array(forKey: "go_crashes") as? [[String: String]]
        else { return }
        lock.lock()
        defer { lock.unlock() }
        do {
            for crash in crashes.suffix(limit) {
                try write([
                    "functionName": String((crash["functionName"] ?? "").prefix(120)),
                    "stackTrace": String((crash["stackTrace"] ?? "").prefix(48_000)),
                    "source": "dxcore",
                ])
            }
            defaults.removeObject(forKey: "go_crashes")
        } catch {
            NSLog("Could not migrate DXcore panics")
        }
    }

    private static func write(_ report: [String: String]) throws {
        let files = FileManager.default
        guard let container = files.containerURL(forSecurityApplicationGroupIdentifier: group)
        else { throw CocoaError(.fileNoSuchFile) }
        let directory = container.appendingPathComponent("defyx/go-panics", isDirectory: true)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let id = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
        let url = directory.appendingPathComponent(id).appendingPathExtension("json")
        try JSONEncoder().encode(report).write(to: url, options: .atomic)

        let queued = try files.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: .skipsHiddenFiles
        ).filter { $0.pathExtension == "json" }
        guard queued.count > limit else { return }
        let dated = queued.map { file in
            (file, (try? file.resourceValues(forKeys: [.contentModificationDateKey])
                .contentModificationDate) ?? .distantPast)
        }
        for (file, _) in dated.sorted(by: { $0.1 > $1.1 }).dropFirst(limit) {
            try? files.removeItem(at: file)
        }
    }
}
