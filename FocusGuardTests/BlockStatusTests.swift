import XCTest

final class BlockStatusTests: XCTestCase {
    private let cal = ScheduleTests.utc
    private let nineToFive = Schedule(startMinutes: 9 * 60, endMinutes: 17 * 60, isEnabled: true)
    private let overnight = Schedule(startMinutes: 22 * 60, endMinutes: 6 * 60, isEnabled: true)

    private func status(manual: Bool = false, targets: Bool = true, _ schedule: Schedule,
                        _ hour: Int, _ minute: Int = 0) -> BlockStatus {
        BlockStatus(manualBlock: manual, hasTargets: targets, schedule: schedule,
                    now: ScheduleTests.at(hour, minute), calendar: cal)
    }

    private func t(_ minutes: Int) -> String { ScheduleViewModel.timeText(minutes, calendar: cal) }

    func testNoScheduleNoBlock() {
        let s = status(.default, 12)
        XCTAssertEqual(s.active, .off)
        XCTAssertFalse(s.isBlocking)
        XCTAssertNil(s.nextWindow)
        XCTAssertEqual(s.activeText, "Not blocking")
        XCTAssertEqual(s.nextWindowText, "No schedule")
    }

    func testDisabledScheduleIsIgnoredEvenInsideItsHours() {
        var disabled = nineToFive
        disabled.isEnabled = false
        let s = status(disabled, 12)
        XCTAssertEqual(s.active, .off)
        XCTAssertNil(s.nextWindow)
    }

    func testBeforeWindowNextIsToday() {
        let s = status(nineToFive, 8, 59)
        XCTAssertEqual(s.active, .off)
        XCTAssertEqual(s.nextWindow, .init(day: .today, startMinutes: 540, endMinutes: 1020))
        XCTAssertEqual(s.nextWindowText, "Today \(t(540)) – \(t(1020))")
    }

    func testStartIsInclusive() {
        let s = status(nineToFive, 9, 0)
        XCTAssertEqual(s.active, .scheduled(untilMinutes: 1020))
        XCTAssertTrue(s.isBlocking)
        XCTAssertEqual(s.activeText, "Blocking now until \(t(1020)) (schedule)")
        XCTAssertEqual(s.nextWindow?.day, .tomorrow)
    }

    func testEndIsExclusive() {
        let s = status(nineToFive, 17, 0)
        XCTAssertEqual(s.active, .off)
        XCTAssertEqual(s.nextWindowText, "Tomorrow \(t(540)) – \(t(1020))")
    }

    func testOvernightBeforeMidnight() {
        let s = status(overnight, 23, 30)
        XCTAssertEqual(s.active, .scheduled(untilMinutes: 360))
        XCTAssertEqual(s.nextWindow?.day, .tomorrow)
    }

    func testOvernightAfterMidnightNextStartIsLaterToday() {
        let s = status(overnight, 2)
        XCTAssertEqual(s.active, .scheduled(untilMinutes: 360))
        XCTAssertEqual(s.nextWindow?.day, .today)
    }

    func testOvernightDaytimeIsOff() {
        let s = status(overnight, 12)
        XCTAssertEqual(s.active, .off)
        XCTAssertEqual(s.nextWindow?.day, .today)
    }

    func testInsideWindowWithNothingSelectedIsNotBlocking() {
        let s = status(targets: false, nineToFive, 12)
        XCTAssertEqual(s.active, .scheduledWithNothingSelected)
        XCTAssertFalse(s.isBlocking)
        XCTAssertEqual(s.activeText, "Schedule is on, but nothing is selected to block")
    }

    func testManualOutsideWindow() {
        let s = status(manual: true, nineToFive, 20)
        XCTAssertEqual(s.active, .manual(until: nil))
        XCTAssertTrue(s.isBlocking)
        XCTAssertEqual(s.activeText, "Blocking now (Block now is on)")
        XCTAssertEqual(s.nextWindow?.day, .tomorrow)
    }

    func testManualWinsInsideWindow() {
        // Block now keeps shields past the window's end, so "until <end>" would be wrong.
        XCTAssertEqual(status(manual: true, nineToFive, 12).active, .manual(until: nil))
    }

    func testManualWithoutSchedule() {
        let s = status(manual: true, .default, 12)
        XCTAssertEqual(s.active, .manual(until: nil))
        XCTAssertEqual(s.nextWindowText, "No schedule")
    }

    func testLockedManualShowsEnd() {
        let end = ScheduleTests.at(12, 0).addingTimeInterval(86_400)
        let s = BlockStatus(manualBlock: true, manualUntil: end, hasTargets: true, schedule: .default,
                            now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(s.active, .manual(until: end))
        XCTAssertTrue(s.isBlocking)
        XCTAssertEqual(s.activeText, "Blocking now until \(BlockNowViewModel.dateText(end, calendar: ScheduleTests.utc)) (locked)")
    }
}
