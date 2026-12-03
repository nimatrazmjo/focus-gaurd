import DeviceActivity
import XCTest

final class BlockLockTests: XCTestCase {
    private let cal = ScheduleTests.utc

    func testEndIsWholeDaysFromTheStartMinute() {
        let now = ScheduleTests.at(12, 0).addingTimeInterval(42)   // 12:00:42
        XCTAssertEqual(BlockLock.end(days: 1, from: now, calendar: cal), ScheduleTests.at(12, 0).addingTimeInterval(86_400))
        XCTAssertEqual(BlockLock.end(days: 365, from: now, calendar: cal),
                       cal.date(byAdding: .day, value: 365, to: ScheduleTests.at(12, 0)))
    }

    func testOutOfRangeHasNoEnd() {
        for days in [-1, 0, 366, 10_000] {
            XCTAssertNil(BlockLock.end(days: days, from: ScheduleTests.at(12, 0), calendar: cal), "\(days)")
        }
    }

    func testEndScheduleRepeatsDailyAtTheEndTime() {
        let s = BlockLock.endSchedule(for: ScheduleTests.at(21, 30), calendar: cal)
        XCTAssertEqual(s.intervalStart.hour, 21)
        XCTAssertEqual(s.intervalStart.minute, 30)
        XCTAssertEqual(s.intervalEnd.hour, 21)
        XCTAssertEqual(s.intervalEnd.minute, 45)
        XCTAssertTrue(s.repeats)
    }

    func testEndScheduleWrapsPastMidnight() {
        let s = BlockLock.endSchedule(for: ScheduleTests.at(23, 50), calendar: cal)
        XCTAssertEqual(s.intervalEnd.hour, 0)
        XCTAssertEqual(s.intervalEnd.minute, 5)
    }

    /// #17: the exact end is absolute — full date + time zone, no repeat.
    func testExactEndSchedulePinsDateAndTimeZone() throws {
        var ny = Calendar(identifier: .gregorian)
        ny.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let end = try XCTUnwrap(ny.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 9, minute: 0)))
        let s = BlockLock.exactEndSchedule(for: end, calendar: ny)
        XCTAssertFalse(s.repeats)
        XCTAssertEqual(s.intervalStart.timeZone, ny.timeZone)
        XCTAssertEqual(s.intervalStart.date, end, "start resolves to the exact end instant")
        XCTAssertEqual(s.intervalEnd.date, end.addingTimeInterval(15 * 60))
        // Read in another zone (user flew to London), the instant is unchanged.
        var london = s.intervalStart
        london.calendar?.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        XCTAssertEqual(london.date, end)
    }

    /// #19: the lock promise names the Settings exit it can't block.
    func testCommitmentCopyDisclosesSettingsExit() {
        XCTAssertTrue(LockDurationSheet.commitmentFooter.contains("Screen Time access in Settings removes the blocks"))
        let promises = [LockDurationSheet.commitmentFooter, BlockNowSection.lockedFooter,
                        BlockNowSection.unlockedFooter, BlockNowSection.offFooter]
        for copy in promises {
            XCTAssertFalse(copy.lowercased().contains("can't"), "absolute promise iOS can break: \(copy)")
            XCTAssertFalse(copy.lowercased().contains("cannot"), copy)
        }
    }

    func testWindowEnd() {
        let day = Schedule(startMinutes: 9 * 60, endMinutes: 17 * 60, isEnabled: true)
        XCTAssertEqual(day.end(ofWindowContaining: ScheduleTests.at(12, 0), calendar: cal), ScheduleTests.at(17, 0))
        XCTAssertNil(day.end(ofWindowContaining: ScheduleTests.at(17, 0), calendar: cal), "end is exclusive")
        let night = Schedule(startMinutes: 22 * 60, endMinutes: 7 * 60, isEnabled: true)
        XCTAssertEqual(night.end(ofWindowContaining: ScheduleTests.at(23, 0), calendar: cal),
                       ScheduleTests.at(7, 0).addingTimeInterval(86_400), "overnight ends tomorrow")
        XCTAssertEqual(night.end(ofWindowContaining: ScheduleTests.at(3, 0), calendar: cal), ScheduleTests.at(7, 0))
    }
}
