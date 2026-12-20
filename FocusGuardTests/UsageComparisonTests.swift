import XCTest

final class UsageComparisonTests: XCTestCase {
    private let c = UsageWindowTests.calendar()   // UTC, Monday first
    private let h: TimeInterval = 3600

    private func day(_ d: Int, month: Int = 12, cal: Calendar? = nil) -> DateInterval {
        let cal = cal ?? c
        let start = UsageWindowTests.date(cal, 2026, month, d)
        return DateInterval(start: start, end: cal.date(byAdding: .day, value: 1, to: start)!)
    }

    private func sample(_ d: Int, _ hours: Double, month: Int = 12) -> UsageSample {
        UsageSample(interval: day(d, month: month), duration: hours * h)
    }

    /// Thursday 2026-12-17 14:00: this week Mon 14 … Sun 20, last week Mon 7 … Sun 13.
    private var thursday: Date { UsageWindowTests.date(c, 2026, 12, 17, 14) }

    func testEmpty() {
        let u = UsageComparison(samples: [], now: thursday, calendar: c)
        XCTAssertEqual(u.days.count, 7)
        XCTAssertEqual(u.days.map(\.symbol), ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
        XCTAssertEqual(u.days.map(\.weekday), [2, 3, 4, 5, 6, 7, 1])
        XCTAssertEqual(u.todayIndex, 3)
        XCTAssertTrue(u.today.isToday)
        XCTAssertEqual(u.days.map(\.isFuture), [false, false, false, false, true, true, true])
        XCTAssertFalse(u.hasData)
        XCTAssertNil(u.thisWeekAverage)
        XCTAssertNil(u.delta)
    }

    func testPairsAveragesAndDelta() {
        let samples = [7, 8, 9, 10, 11, 12, 13].map { sample($0, 4) }      // last week 4 h/day
            + [sample(14, 3), sample(15, 3), sample(16, 3), sample(17, 1)]   // this week, today 1 h so far
        let u = UsageComparison(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(u.days.map(\.lastWeek), Array(repeating: 4 * h, count: 7))
        XCTAssertEqual(u.days.map(\.thisWeek), [3 * h, 3 * h, 3 * h, 1 * h, nil, nil, nil])
        XCTAssertEqual(u.today.thisWeek, 1 * h)
        XCTAssertEqual(u.today.lastWeek, 4 * h)
        XCTAssertEqual(u.thisWeekAverage, 3 * h, "today (partial) is not averaged")
        XCTAssertEqual(u.lastWeekSameSpanAverage, 4 * h)
        XCTAssertEqual(u.lastWeekAverage, 4 * h)
        XCTAssertEqual(u.delta!, -0.25, accuracy: 1e-9)
    }

    func testLikeForLikeUsesSameWeekdays() {
        // Last week: Mon–Wed 2 h, Thu–Sun 10 h. Only Mon–Wed count against this week's Mon–Wed.
        let samples = [7, 8, 9].map { sample($0, 2) } + [10, 11, 12, 13].map { sample($0, 10) }
            + [14, 15, 16].map { sample($0, 3) }
        let u = UsageComparison(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(u.lastWeekSameSpanAverage, 2 * h)
        XCTAssertEqual(u.delta!, 0.5, accuracy: 1e-9)
        XCTAssertEqual(u.lastWeekAverage!, (6 + 40) * h / 7, accuracy: 1e-6)
    }

    func testMissingIsNotZero() {
        let samples = [sample(7, 0), sample(14, 2)]   // Monday last week: zero, not missing
        let u = UsageComparison(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(u.days[0].lastWeek, 0)
        XCTAssertNil(u.days[1].lastWeek)
        XCTAssertNil(u.delta, "last week's base is 0")
        XCTAssertTrue(u.hasData)
    }

    func testFirstDayOfWeekHasNoAverageButToday() {
        let monday = UsageWindowTests.date(c, 2026, 12, 14, 9)
        let u = UsageComparison(samples: [sample(7, 5), sample(14, 1)], now: monday, calendar: c)
        XCTAssertEqual(u.todayIndex, 0)
        XCTAssertEqual(u.today.thisWeek, 1 * h)
        XCTAssertEqual(u.today.lastWeek, 5 * h)
        XCTAssertNil(u.thisWeekAverage)
        XCTAssertNil(u.delta)
    }

    func testLastWeekOnly() {
        let u = UsageComparison(samples: [7, 8, 9, 10, 11, 12, 13].map { sample($0, 2) },
                                now: UsageWindowTests.date(c, 2026, 12, 14, 0, 0, 1), calendar: c)
        XCTAssertTrue(u.hasData)
        XCTAssertEqual(u.days.compactMap(\.thisWeek), [])
        XCTAssertEqual(u.lastWeekAverage, 2 * h)
    }

    func testOutOfWindowAndFutureIgnored() {
        let samples = [sample(6, 9), sample(21, 9), sample(18, 9), sample(14, 1)]
        let u = UsageComparison(samples: samples, now: thursday, calendar: c)
        XCTAssertNil(u.days[4].thisWeek, "Friday is in the future")
        XCTAssertEqual(u.days.compactMap(\.thisWeek), [1 * h])
        XCTAssertEqual(u.days.compactMap(\.lastWeek), [])
    }

    func testMultipleDataSetsAreSummed() {
        let u = UsageComparison(samples: [sample(15, 1), sample(15, 0.5)], now: thursday, calendar: c)
        XCTAssertEqual(u.days[1].thisWeek, 1.5 * h)
    }

    func testTimeZoneShiftKeepsDay() {
        // Segment recorded in Tokyo (UTC+9) for Tue 15th, read on a UTC calendar.
        var tokyo = UsageWindowTests.calendar("Asia/Tokyo")
        tokyo.firstWeekday = 2
        let u = UsageComparison(samples: [UsageSample(interval: day(15, cal: tokyo), duration: 2 * h)],
                                now: thursday, calendar: c)
        XCTAssertEqual(u.days[1].thisWeek, 2 * h)
        XCTAssertNil(u.days[0].thisWeek)
    }

    func testDSTDaysBucketCorrectly() {
        let ny = UsageWindowTests.calendar("America/New_York")
        // Week of Mon 2026-10-26; fall back on Sun 11-01 (25 h day). Now: Mon 11-02.
        func nyDay(_ m: Int, _ d: Int) -> DateInterval {
            let s = UsageWindowTests.date(ny, 2026, m, d)
            return DateInterval(start: s, end: ny.date(byAdding: .day, value: 1, to: s)!)
        }
        let samples = [UsageSample(interval: nyDay(10, 31), duration: 1 * h),
                       UsageSample(interval: nyDay(11, 1), duration: 2 * h),
                       UsageSample(interval: nyDay(11, 2), duration: 3 * h)]
        let u = UsageComparison(samples: samples, now: UsageWindowTests.date(ny, 2026, 11, 2, 18), calendar: ny)
        XCTAssertEqual(nyDay(11, 1).duration, 25 * h)
        XCTAssertEqual(u.days.map(\.lastWeek), [nil, nil, nil, nil, nil, 1 * h, 2 * h])
        XCTAssertEqual(u.today.thisWeek, 3 * h)
    }

    func testSundayFirstLocaleOrder() {
        let sun = UsageWindowTests.calendar(firstWeekday: 1)
        let u = UsageComparison(samples: [], now: UsageWindowTests.date(sun, 2026, 12, 17, 14), calendar: sun)
        XCTAssertEqual(u.days.map(\.symbol), ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"])
        XCTAssertEqual(u.todayIndex, 4)
    }
}
