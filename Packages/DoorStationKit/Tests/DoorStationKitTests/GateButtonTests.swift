import XCTest
@testable import DoorStationKit

final class GateButtonTests: XCTestCase {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    private func after(_ seconds: TimeInterval) -> Date {
        start.addingTimeInterval(seconds)
    }

    func testOneTapNeverOpens() {
        var button = GateButton()
        XCTAssertEqual(button.tap(at: start), .armed)
        XCTAssertEqual(button.phase(at: start), .armed)
    }

    func testSecondTapOpens() {
        var button = GateButton()
        _ = button.tap(at: start)
        XCTAssertEqual(button.tap(at: after(2)), .open)
        XCTAssertEqual(button.phase(at: after(2)), .sending)
    }

    func testLateSecondTapOnlyArmsAgain() {
        var button = GateButton()
        _ = button.tap(at: start)
        XCTAssertEqual(button.tap(at: after(GateButton.armedDuration)), .armed)
    }

    func testIgnoresTapsWhileSendingAndAfterSuccess() {
        var button = GateButton()
        _ = button.tap(at: start)
        _ = button.tap(at: after(1))
        XCTAssertEqual(button.tap(at: after(2)), .ignored)

        button.finish(error: nil, at: after(3))
        XCTAssertEqual(button.phase(at: after(3)), .sent)
        XCTAssertEqual(button.tap(at: after(4)), .ignored)
        XCTAssertEqual(button.phase(at: after(3 + GateButton.resultDuration)), .idle)
    }

    func testFailureNeedsTwoTapsAgain() {
        var button = GateButton()
        _ = button.tap(at: start)
        _ = button.tap(at: after(1))
        button.finish(error: .unreachable, at: after(2))
        XCTAssertEqual(button.phase(at: after(2)), .failed(.unreachable))
        XCTAssertEqual(button.tap(at: after(3)), .armed)
    }

    func testRecoversWhenTheWidgetProcessDiesWhileSending() {
        var button = GateButton()
        _ = button.tap(at: start)
        _ = button.tap(at: after(1))
        XCTAssertEqual(button.phase(at: after(1 + GateButton.sendingDuration)), .idle)
    }
}
