import Cocoa
import XCTest

@testable import Defyx

/// Where the window may be restored: anywhere its title bar can be dragged.
class WindowPositionTests: XCTestCase {
  /// A 1440x900 screen without its menu bar and Dock, and one to its right.
  private let main = NSRect(x: 0, y: 70, width: 1440, height: 805)
  private let second = NSRect(x: 1440, y: 0, width: 1920, height: 1055)

  private func isReachable(x: CGFloat, y: CGFloat, on screens: [NSRect]) -> Bool {
    MainFlutterWindow.isTitleBarReachable(
      NSRect(x: x, y: y, width: 393, height: 768), titleBarHeight: 28, in: screens)
  }

  func testKeepsAWindowInsideTheScreen() {
    XCTAssertTrue(isReachable(x: 100, y: 80, on: [main]))
    XCTAssertTrue(isReachable(x: 100, y: main.maxY - 768, on: [main]))
  }

  func testKeepsAWindowOverTheDockOrPastTheBottom() {
    XCTAssertTrue(isReachable(x: 100, y: 40, on: [main]))
    XCTAssertTrue(isReachable(x: 100, y: -400, on: [main]))
  }

  func testKeepsAWindowPartlyPastASide() {
    XCTAssertTrue(isReachable(x: -200, y: 80, on: [main]))
    XCTAssertTrue(isReachable(x: 1300, y: 80, on: [main]))
    XCTAssertFalse(isReachable(x: -300, y: 80, on: [main]))
    XCTAssertFalse(isReachable(x: 1350, y: 80, on: [main]))
  }

  func testRejectsATitleBarBehindTheDockOrTheMenuBar() {
    XCTAssertTrue(isReachable(x: 100, y: 70 - 768 + 28, on: [main]))
    XCTAssertFalse(isReachable(x: 100, y: 70 - 768 + 27, on: [main]))
    XCTAssertFalse(isReachable(x: 100, y: main.maxY - 768 + 1, on: [main]))
  }

  func testRejectsAWindowOnAnUnpluggedScreen() {
    XCTAssertTrue(isReachable(x: 2000, y: 100, on: [main, second]))
    XCTAssertFalse(isReachable(x: 2000, y: 100, on: [main]))
    XCTAssertFalse(isReachable(x: 100, y: 80, on: []))
  }
}
