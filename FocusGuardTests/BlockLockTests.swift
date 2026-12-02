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
