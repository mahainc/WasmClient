import XCTest

@testable import WasmClientLive

/// The wait for an action the running guest lacks, while the downloaded guest is pending.
final class MissingActionDeadlineTests: XCTestCase {
    private let start = ContinuousClock.now

    func testStartsWithTheShortWindow() {
        let wait = MissingActionWait(start: start)
        XCTAssertEqual(wait.deadline, start + MissingActionWait.window)
    }

    func testExtendSlidesTheDeadlinePastNow() {
        var wait = MissingActionWait(start: start)
        let now = start + .seconds(40)
        wait.extend(now: now)
        XCTAssertEqual(wait.deadline, now + MissingActionWait.window)
    }

    func testExtendIsCappedAtTheDownloadLimit() {
        var wait = MissingActionWait(start: start)
        wait.extend(now: start + .seconds(179))
        XCTAssertEqual(wait.deadline, start + MissingActionWait.downloadCap)
    }

    func testExtendNeverMovesTheDeadlineBack() {
        var wait = MissingActionWait(start: start)
        wait.extend(now: start + .seconds(60))
        let later = wait.deadline
        wait.extend(now: start + .seconds(30))
        XCTAssertEqual(wait.deadline, later)
    }
}
