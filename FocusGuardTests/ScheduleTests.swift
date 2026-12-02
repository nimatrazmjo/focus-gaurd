import DeviceActivity
import XCTest

final class ScheduleTests: XCTestCase {
    static var utc: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        c.locale = Locale(identifier: "en_US_POSIX")
        return c
    }()

    static func at(_ hour: Int, _ minute: Int) -> Date {
        utc.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: hour, minute: minute))!
    }

    private func s(_ start: Int, _ end: Int) -> Schedule { Schedule(startMinutes: start, endMinutes: end, isEnabled: true) }

    func testValidation() {
        XCTAssertNil(s(9 * 60, 17 * 60).validate())
        XCTAssertNil(s(22 * 60, 7 * 60).validate(), "overnight is valid")
        XCTAssertNil(s(600, 615).validate(), "exactly 15 minutes")
        XCTAssertEqual(s(600, 614).validate(), .tooShort)
        XCTAssertEqual(s(1435, 9).validate(), .tooShort, "14 minutes across midnight")
        XCTAssertEqual(s(600, 600).validate(), .sameStartAndEnd)
        XCTAssertEqual(s(-1, 600).validate(), .outOfRange)
        XCTAssertEqual(s(600, 1440).validate(), .outOfRange)
    }

    func testDurationAndMidnight() {
        XCTAssertEqual(s(9 * 60, 17 * 60).durationMinutes, 480)
        XCTAssertEqual(s(22 * 60, 7 * 60).durationMinutes, 540)
        XCTAssertFalse(s(9 * 60, 17 * 60).crossesMidnight)
        XCTAssertTrue(s(22 * 60, 7 * 60).crossesMidnight)
    }

    func testContainsDaytimeWindow() {
        let day = s(9 * 60, 17 * 60)
        XCTAssertFalse(day.contains(Self.at(8, 59), calendar: Self.utc))
        XCTAssertTrue(day.contains(Self.at(9, 0), calendar: Self.utc), "start inclusive")
        XCTAssertTrue(day.contains(Self.at(16, 59), calendar: Self.utc))
        XCTAssertFalse(day.contains(Self.at(17, 0), calendar: Self.utc), "end exclusive")
    }

    func testContainsOvernightWindow() {
        let night = s(22 * 60, 7 * 60)
        XCTAssertTrue(night.contains(Self.at(23, 30), calendar: Self.utc))
        XCTAssertTrue(night.contains(Self.at(0, 0), calendar: Self.utc))
        XCTAssertTrue(night.contains(Self.at(6, 59), calendar: Self.utc))
        XCTAssertFalse(night.contains(Self.at(7, 0), calendar: Self.utc))
        XCTAssertFalse(night.contains(Self.at(12, 0), calendar: Self.utc))
        XCTAssertTrue(night.contains(Self.at(22, 0), calendar: Self.utc))
    }

    func testDeviceActivityScheduleComponents() {
        let das = s(22 * 60 + 30, 7 * 60 + 5).deviceActivitySchedule
        XCTAssertEqual(das.intervalStart, DateComponents(hour: 22, minute: 30))
        XCTAssertEqual(das.intervalEnd, DateComponents(hour: 7, minute: 5))
        XCTAssertTrue(das.repeats)
    }

    func testDefaultIsDisabledWorkday() {
        XCTAssertEqual(Schedule.default, Schedule(startMinutes: 540, endMinutes: 1020, isEnabled: false))
        XCTAssertNil(Schedule.default.validate())
    }
}
