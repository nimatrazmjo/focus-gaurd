import DeviceActivity
import XCTest

final class UsageWindowTests: XCTestCase {
    static func calendar(_ tz: String = "UTC", firstWeekday: Int = 2) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: tz)!
        c.locale = Locale(identifier: "en_US_POSIX")
        c.firstWeekday = firstWeekday
        return c
    }

    static func date(_ c: Calendar, _ y: Int, _ mo: Int, _ d: Int, _ h: Int = 0, _ mi: Int = 0, _ s: Int = 0) -> Date {
        c.date(from: DateComponents(year: y, month: mo, day: d, hour: h, minute: mi, second: s))!
    }

    func testMondayWeekStart() {
        let c = Self.calendar(firstWeekday: 2)
        // Sunday 2026-12-20 belongs to the week starting Monday 2026-12-14.
        let now = Self.date(c, 2026, 12, 20, 15, 30)
        XCTAssertEqual(UsageWindow.weekStart(for: now, calendar: c), Self.date(c, 2026, 12, 14))
        XCTAssertEqual(UsageWindow.comparisonInterval(now: now, calendar: c),
                       DateInterval(start: Self.date(c, 2026, 12, 7), end: Self.date(c, 2026, 12, 21)))
    }

    func testSundayWeekStart() {
        let c = Self.calendar(firstWeekday: 1)
        let now = Self.date(c, 2026, 12, 20, 15, 30)   // a Sunday: first day of its week
        XCTAssertEqual(UsageWindow.weekStart(for: now, calendar: c), Self.date(c, 2026, 12, 20))
        XCTAssertEqual(UsageWindow.comparisonInterval(now: now, calendar: c),
                       DateInterval(start: Self.date(c, 2026, 12, 13), end: Self.date(c, 2026, 12, 21)))
    }

    func testSameDayGivesEqualFilterAndMidnightChangesIt() {
        let c = Self.calendar()
        let morning = UsageWindow.filter(now: Self.date(c, 2026, 12, 16, 0, 0, 0), calendar: c)
        let night = UsageWindow.filter(now: Self.date(c, 2026, 12, 16, 23, 59, 59), calendar: c)
        let next = UsageWindow.filter(now: Self.date(c, 2026, 12, 17), calendar: c)
        XCTAssertEqual(morning, night)
        XCTAssertNotEqual(night, next)
    }

    func testFilterShape() {
        let c = Self.calendar()
        let now = Self.date(c, 2026, 12, 16, 9)
        let expected = DeviceActivityFilter(
            segment: .daily(during: UsageWindow.comparisonInterval(now: now, calendar: c)),
            users: .all, devices: .init([.iPhone]))
        XCTAssertEqual(UsageWindow.filter(now: now, calendar: c), expected)
        XCTAssertNotEqual(UsageWindow.filter(now: now, calendar: c),
                          DeviceActivityFilter(segment: .daily(during: UsageWindow.comparisonInterval(now: now, calendar: c)),
                                               users: .children, devices: .init([.iPhone])))
    }

    func testDSTWeeksStillStartAtMidnight() {
        let c = Self.calendar("America/New_York")
        // Spring forward 2026-03-08 (Sunday): week Mon 03-02 … Sun 03-08 is 167 h long.
        let spring = UsageWindow.comparisonInterval(now: Self.date(c, 2026, 3, 10, 12), calendar: c)
        XCTAssertEqual(spring.start, Self.date(c, 2026, 3, 2))
        XCTAssertEqual(spring.end, Self.date(c, 2026, 3, 11))
        // Fall back 2026-11-01 (Sunday).
        let fall = UsageWindow.comparisonInterval(now: Self.date(c, 2026, 11, 2, 1), calendar: c)
        XCTAssertEqual(fall.start, Self.date(c, 2026, 10, 26))
        XCTAssertEqual(fall.end, Self.date(c, 2026, 11, 3))
    }

    func testYearBoundary() {
        let c = Self.calendar()
        let now = Self.date(c, 2027, 1, 1, 8)   // Friday; week starts Mon 2026-12-28
        XCTAssertEqual(UsageWindow.comparisonInterval(now: now, calendar: c),
                       DateInterval(start: Self.date(c, 2026, 12, 21), end: Self.date(c, 2027, 1, 2)))
    }
}
