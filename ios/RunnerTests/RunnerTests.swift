import Flutter
import UIKit
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  override func setUp() {
    super.setUp()
    AdMobEngineGuard.install()
  }

  // Crashlytics: an ad that loaded while iOS had the engine stopped ended
  // the app with "Sending a message before the FlutterEngine has been run".
  // Without the guard, this test ends the same way.
  func testAdMobEventToAStoppedEngineIsDropped() {
    let engine = FlutterEngine(name: "stopped", project: nil)
    XCTAssertNil(engine.isolateId)

    var replied = false
    engine.binaryMessenger.send(
      onChannel: AdMobEngineGuard.channel, message: Data()
    ) { reply in
      XCTAssertNil(reply)
      replied = true
    }
    engine.binaryMessenger.send(onChannel: AdMobEngineGuard.channel, message: Data())
    XCTAssertTrue(replied)
  }

  // Messages to a running engine still go through the engine's own send.
  // A channel without a Dart handler buffers one message; a second one
  // pushes the first out, which answers it with nil.
  func testARunningEngineStillGetsMessages() throws {
    let engine = try XCTUnwrap(runningAppEngine(), "the app's engine never ran")
    let delivered = expectation(description: "the engine took the message")
    engine.binaryMessenger.send(onChannel: "defyx.test/unhandled", message: Data()) { _ in
      delivered.fulfill()
    }
    engine.binaryMessenger.send(onChannel: "defyx.test/unhandled", message: Data())
    wait(for: [delivered], timeout: 10)
  }

  private func runningAppEngine() -> FlutterEngine? {
    let deadline = Date().addingTimeInterval(60)
    while Date() < deadline {
      let engine = UIApplication.shared.connectedScenes
        .compactMap { ($0 as? UIWindowScene)?.windows.first?.rootViewController as? FlutterViewController }
        .first?.engine
      if let engine, engine.isolateId != nil { return engine }
      RunLoop.current.run(until: Date().addingTimeInterval(0.2))
    }
    return nil
  }

  func testOnlyTheAdMobChannelWithoutAnIsolateIsDropped() {
    XCTAssertTrue(AdMobEngineGuard.drops(channel: AdMobEngineGuard.channel, isolateId: nil))
    XCTAssertFalse(AdMobEngineGuard.drops(channel: AdMobEngineGuard.channel, isolateId: "isolates/1"))
    XCTAssertFalse(AdMobEngineGuard.drops(channel: "com.defyx.vpn_events", isolateId: nil))
  }
}
