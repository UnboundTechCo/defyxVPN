import XCTest

@testable import Runner

/// How the tunnel keeps the core's sums, and what the app reads of them.
/// Every line is the core's JSON, here with "since" and one more number.
class DataUseRunsTests: XCTestCase {
  private let group = "data-use-test"
  private var runs: DataUseRuns!

  override func setUpWithError() throws {
    runs = try XCTUnwrap(DataUseRuns(group: group))
  }

  override func tearDown() {
    UserDefaults(suiteName: group)?.removePersistentDomain(forName: group)
  }

  func testNothingWasKept() {
    XCTAssertNil(runs.read())
  }

  // The app shows what the connection carried so far, as often as it asks.
  func testTheRunningOneIsReadEachTime() {
    keep(since: 1, down: 10, at: 5)
    XCTAssertEqual(runs.read(), "[\(run(1, 10, until: 5))]")
    XCTAssertEqual(runs.read(), "[\(run(1, 10, until: 5))]")
    keep(since: 1, down: 30, at: 9)
    XCTAssertEqual(runs.read(), "[\(run(1, 30, until: 9))]")
  }

  // The user disconnects in the system's settings while the app is closed,
  // and connects again: what went through until then isn't lost.
  func testARunThatEndedWithoutTheAppIsReadOnce() {
    keep(since: 1, down: 10, at: 5)
    keep(since: 7, down: 2, at: 8)
    XCTAssertEqual(runs.read(), "[\(run(1, 10, until: 5)),\(run(7, 2, until: 8))]")
    XCTAssertEqual(runs.read(), "[\(run(7, 2, until: 8))]")
    keep(since: 7, down: 4, at: 9)
    XCTAssertEqual(runs.read(), "[\(run(7, 4, until: 9))]")
  }

  // Nothing of it stays on the device longer than the app needs it.
  func testTheTunnelDropsWhatTheAppHasRead() {
    keep(since: 1, down: 10, at: 5)
    keep(since: 7, down: 2, at: 8)
    _ = runs.read()
    keep(since: 7, down: 3, at: 9)
    XCTAssertEqual(
      UserDefaults(suiteName: group)?.stringArray(forKey: "data_use"), [run(7, 3, until: 9)])
  }

  // The app isn't opened for two days while the VPN stays on: each day keeps
  // what went through on it, and the app reads each of the past ones once.
  func testARunOverMidnightKeepsWhatEachDayEndedWith() {
    let day = 86_400_000
    let noon = Int(Calendar.current.startOfDay(for: Date()).timeIntervalSince1970) * 1000 + day / 2
    keep(since: 1, down: 10, at: noon - 1)
    keep(since: 1, down: 20, at: noon)
    keep(since: 1, down: 50, at: noon + day)
    keep(since: 1, down: 60, at: noon + 2 * day)
    let today = run(1, 60, until: noon + 2 * day)
    XCTAssertEqual(
      runs.read(),
      "[\(run(1, 20, until: noon)),\(run(1, 50, until: noon + day)),\(today)]")
    XCTAssertEqual(runs.read(), "[\(today)]")

    // The run's own end is still told, though its days were read before.
    keep(since: 1, down: 70, at: noon + 2 * day + 1)
    keep(since: 9, down: 1, at: noon + 2 * day + 2)
    XCTAssertEqual(
      runs.read(),
      "[\(run(1, 70, until: noon + 2 * day + 1)),\(run(9, 1, until: noon + 2 * day + 2))]")
  }

  // A run is told by its start alone, so a clock that was set back loses none.
  func testAnEarlierStartIsAnotherRun() {
    keep(since: 7, down: 2, at: 8)
    keep(since: 3, down: 1, at: 4)
    XCTAssertEqual(runs.read(), "[\(run(7, 2, until: 8)),\(run(3, 1, until: 4))]")
  }

  func testNoMoreThanTwentyRunsAreKept() {
    for since in 1...25 { keep(since: since, down: 1, at: since) }
    let expected = (6...25).map { run($0, 1, until: $0) }.joined(separator: ",")
    XCTAssertEqual(runs.read(), "[\(expected)]")
  }

  func testACoreThatSaysNothingIsNotKept() {
    runs.keep("")
    XCTAssertNil(runs.read())
  }

  // While the tunnel is up, and once more as it ends.
  func testTheKeeperKeepsWhatIsNew() throws {
    var sums = "{\"since\":1,\"down\":0}"
    let counted = NSLock()
    let keeper = DataUseKeeper(runs: runs) { counted.withLock { sums } }
    keeper.start(every: 0.02)
    keeper.stop()
    XCTAssertNil(runs.read(), "nothing went through")

    keeper.start(every: 0.02)
    counted.withLock { sums = "{\"since\":1,\"down\":10}" }
    let kept = expectation(
      for: NSPredicate { _, _ in self.runs.read()?.contains("\"down\":10") ?? false },
      evaluatedWith: nil)
    wait(for: [kept], timeout: 10)

    counted.withLock { sums = "{\"since\":1,\"down\":15}" }
    keeper.stop()
    XCTAssertTrue(try XCTUnwrap(runs.read()).contains("\"down\":15"))
  }

  private func keep(since: Int, down: Int, at now: Int) {
    runs.keep(
      "{\"since\":\(since),\"down\":\(down)}",
      now: Date(timeIntervalSince1970: Double(now) / 1000))
  }

  private func run(_ since: Int, _ down: Int, until: Int) -> String {
    "{\"since\":\(since),\"down\":\(down),\"until\":\(until)}"
  }
}
