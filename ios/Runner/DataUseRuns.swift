import Foundation

/// How much data went through in each run of the core, for the app's
/// Insights. Shared by the app and its packet tunnel, on iPhone and Mac.
///
/// The core counts in the tunnel's process, which ends with the connection
/// and often without the app. So the tunnel keeps the runs in the app group,
/// and the app reads them there. Of a run that goes on over midnight it also
/// keeps the sums each day ended with, so the app can tell the days apart.
/// Only the tunnel writes the runs, and only the app which it has read.
struct DataUseRuns {
    private static let runsKey = "data_use"
    private static let readKey = "data_use_read"
    /// So many runs and days can end before the app is opened again.
    private static let most = 20

    private let defaults: UserDefaults

    init?(group: String = "group.de.unboundtech.defyxvpn") {
        guard let defaults = UserDefaults(suiteName: group) else { return nil }
        self.defaults = defaults
    }

    /// Keeps the `running` one, the core's JSON object, with the time `now`
    /// as its "until", after the ended ones and the earlier days' sums that
    /// the app hasn't read.
    func keep(_ running: String, now: Date = Date()) {
        guard let start = Self.start(of: running) else { return }
        let ended = unread(
            kept.filter { Self.start(of: $0) != start || !Self.ended($0, onDayOf: now) })
        let until = Int((now.timeIntervalSince1970 * 1000).rounded())
        let line = "\(running.dropLast()),\"until\":\(until)}"
        defaults.set(Array((ended + [line]).suffix(Self.most)), forKey: Self.runsKey)
        defaults.synchronize()
    }

    /// The runs as a JSON list: each ended one and each earlier day's sums
    /// once, then the last one, which may still be running. Nil when the
    /// tunnel kept none.
    func read() -> String? {
        let runs = kept
        guard let last = runs.last else { return nil }
        let ended = Array(runs.dropLast())
        let new = unread(ended)
        defaults.set(ended.compactMap(Self.end), forKey: Self.readKey)
        return "[\((new + [last]).joined(separator: ","))]"
    }

    private var kept: [String] { defaults.stringArray(forKey: Self.runsKey) ?? [] }

    private func unread(_ runs: [String]) -> [String] {
        let read = Set(defaults.array(forKey: Self.readKey) as? [Int] ?? [])
        return runs.filter { run in Self.end(of: run).map { !read.contains($0) } ?? false }
    }

    /// When the run began, which tells it from another.
    private static func start(of run: String) -> Int? { number("since", in: run) }

    /// When the run was kept, which tells its days apart.
    private static func end(of run: String) -> Int? { number("until", in: run) }

    private static func ended(_ run: String, onDayOf now: Date) -> Bool {
        guard let end = end(of: run) else { return true }
        let ended = Date(timeIntervalSince1970: Double(end) / 1000)
        return Calendar.current.isDate(ended, inSameDayAs: now)
    }

    private static func number(_ key: String, in run: String) -> Int? {
        let sums = try? JSONSerialization.jsonObject(with: Data(run.utf8)) as? [String: Any]
        return sums?[key] as? Int
    }
}

/// Keeps the core's sums in the app group while the tunnel is up: every
/// minute in which something went through, and at the end.
final class DataUseKeeper {
    private let runs: DataUseRuns?
    private let count: () -> String
    private let queue = DispatchQueue(label: "de.unboundtech.defyxvpn.data-use", qos: .utility)
    private var timer: DispatchSourceTimer?
    /// The sums as they were kept last, or as the tunnel started with them.
    private var last = ""

    /// `count` asks the core for its running sums.
    init(runs: DataUseRuns? = DataUseRuns(), count: @escaping () -> String) {
        self.runs = runs
        self.count = count
    }

    func start(every seconds: TimeInterval = 60) {
        queue.sync {
            last = count()
            timer?.cancel()
            let timer = DispatchSource.makeTimerSource(queue: queue)
            // The tenth lets the system wake for several things at once.
            timer.schedule(
                deadline: .now() + seconds, repeating: seconds,
                leeway: .milliseconds(Int(seconds * 100)))
            timer.setEventHandler { [weak self] in self?.keep() }
            timer.resume()
            self.timer = timer
        }
    }

    /// Returns once the end is kept: the process may be over right after.
    func stop() {
        queue.sync {
            timer?.cancel()
            timer = nil
            keep()
        }
    }

    private func keep() {
        let running = count()
        guard running != last else { return }
        last = running
        runs?.keep(running)
    }
}
