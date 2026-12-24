import DeviceActivity
import XCTest

final class UsageHoursTests: XCTestCase {
    private let c = UsageWindowTests.calendar()
    private let m: TimeInterval = 60

    private func sample(_ day: Int, _ hour: Int, _ minutes: Double, cal: Calendar? = nil) -> UsageSample {
        let cal = cal ?? c
        let start = UsageWindowTests.date(cal, 2026, 12, day, hour)
        return UsageSample(interval: DateInterval(start: start, duration: 3600), duration: minutes * m)
    }

    private var now: Date { UsageWindowTests.date(c, 2026, 12, 17, 14, 30) }

    func testTodayFilter() {
        let interval = UsageWindow.todayInterval(now: now, calendar: c)
        XCTAssertEqual(interval, DateInterval(start: UsageWindowTests.date(c, 2026, 12, 17), end: UsageWindowTests.date(c, 2026, 12, 18)))
        XCTAssertEqual(UsageWindow.todayFilter(now: now, calendar: c),
                       DeviceActivityFilter(segment: .hourly(during: interval), users: .all, devices: .init([.iPhone])))
        XCTAssertEqual(UsageWindow.todayFilter(now: UsageWindowTests.date(c, 2026, 12, 17, 0, 0, 1), calendar: c),
                       UsageWindow.todayFilter(now: UsageWindowTests.date(c, 2026, 12, 17, 23, 59, 59), calendar: c), "day-stable")
    }

    func testBuckets() {
        let u = UsageHours(samples: [sample(17, 8, 20), sample(17, 14, 10), sample(17, 9, 0), sample(17, 8, 5)], now: now, calendar: c)
        XCTAssertEqual(u.hours.count, 24)
        XCTAssertEqual(u.hours[8].duration, 25 * m, "summed")
        XCTAssertEqual(u.hours[9].duration, 0, "zero is not missing")
        XCTAssertNil(u.hours[10].duration)
        XCTAssertEqual(u.currentHour, 14)
        XCTAssertTrue(u.hours[14].isCurrent)
        XCTAssertEqual(u.hours.filter(\.isFuture).count, 9)
        XCTAssertEqual(u.total, 35 * m)
        XCTAssertEqual(u.peak?.hour, 8)
    }

    func testOtherDaysAndFutureIgnored() {
        let u = UsageHours(samples: [sample(16, 20, 30), sample(18, 1, 30), sample(17, 20, 30), sample(17, 0, 3)], now: now, calendar: c)
        XCTAssertEqual(u.total, 3 * m)
        XCTAssertNil(u.hours[20].duration, "future hour")
    }

    func testEmptyAndPeakTies() {
        let empty = UsageHours(samples: [], now: now, calendar: c)
        XCTAssertFalse(empty.hasData)
        XCTAssertNil(empty.peak)
        XCTAssertEqual(empty.total, 0)
        let tie = UsageHours(samples: [sample(17, 11, 10), sample(17, 7, 10)], now: now, calendar: c)
        XCTAssertEqual(tie.peak?.hour, 7, "earliest wins a tie")
    }

    func testFallBackDaySumsRepeatedHour() {
        let ny = UsageWindowTests.calendar("America/New_York")
        // 2026-11-01: 01:00 happens twice (EDT then EST).
        let first = ny.date(from: DateComponents(year: 2026, month: 11, day: 1, hour: 1))!   // EDT
        let second = first.addingTimeInterval(3600)                                          // EST 01:00
        XCTAssertEqual(ny.component(.hour, from: second), 1)
        let u = UsageHours(samples: [UsageSample(interval: DateInterval(start: first, duration: 3600), duration: 10 * m),
                                     UsageSample(interval: DateInterval(start: second, duration: 3600), duration: 5 * m)],
                           now: UsageWindowTests.date(ny, 2026, 11, 1, 12), calendar: ny)
        XCTAssertEqual(u.hours[1].duration, 15 * m)
        XCTAssertEqual(u.hours.count, 24)
    }

    func testSpringForwardDayHasOneEmptyHour() {
        let ny = UsageWindowTests.calendar("America/New_York")
        // 2026-03-08: 02:00 never happens; 23 real hours.
        let day = UsageWindowTests.date(ny, 2026, 3, 8)
        let samples = (0..<23).map { i in
            UsageSample(interval: DateInterval(start: day.addingTimeInterval(Double(i) * 3600), duration: 3600), duration: m)
        }
        let u = UsageHours(samples: samples, now: UsageWindowTests.date(ny, 2026, 3, 8, 23, 30), calendar: ny)
        XCTAssertNil(u.hours[2].duration)
        XCTAssertEqual(u.hours.compactMap(\.duration).count, 23)
        XCTAssertEqual(u.total, 23 * m)
        XCTAssertEqual(u.currentHour, 23)
    }
}
