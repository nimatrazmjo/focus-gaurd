import XCTest

final class TopUsageTests: XCTestCase {
    private let c = UsageWindowTests.calendar()   // UTC, Monday first
    private let h: TimeInterval = 3600
    /// Thursday 2026-12-17 14:00: this week Mon 14 … today Thu 17; last week Mon 7 … Sun 13.
    private var thursday: Date { UsageWindowTests.date(c, 2026, 12, 17, 14) }
    private var mondayMorning: Date { UsageWindowTests.date(c, 2026, 12, 14, 9) }

    private func s(_ key: String, _ day: Int, _ hours: Double) -> (key: String, sample: UsageSample) {
        let start = UsageWindowTests.date(c, 2026, 12, day)
        return (key, UsageSample(interval: DateInterval(start: start, end: c.date(byAdding: .day, value: 1, to: start)!),
                                 duration: hours * h))
    }

    func testRankingIncludesTodayButDeltaUsesCompletedDays() {
        let samples = [s("ig", 14, 2), s("ig", 17, 1), s("fb", 15, 1), s("yt", 16, 4),
                       s("ig", 7, 1), s("ig", 10, 5), s("ig", 11, 9),   // last Thu/Fri: not "same completed days"
                       s("fb", 8, 2)]
        let top = TopUsage(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(top.entries.map(\.key), ["yt", "ig", "fb"])
        let ig = top.entries[1]
        XCTAssertEqual(ig.thisWeek, 3 * h, "ranking includes today so far")
        XCTAssertEqual(ig.thisWeekCompleted, 2 * h, "Mon–Wed")
        XCTAssertEqual(ig.lastWeekSameDays, 1 * h, "last Mon–Wed only; today's weekday excluded")
        XCTAssertEqual(ig.lastWeekTotal, 15 * h)
        XCTAssertEqual(ig.delta!, 1, accuracy: 1e-9)
        XCTAssertFalse(ig.isNewThisWeek)
        XCTAssertEqual(top.entries[2].delta!, -0.5, accuracy: 1e-9)
        XCTAssertNil(top.entries[0].delta, "yt: no use on last Mon–Wed")
        XCTAssertTrue(top.entries[0].isNewThisWeek)
    }

    func testMondayMorningHasNoDelta() {
        let top = TopUsage(samples: [s("ig", 14, 0.33), s("ig", 7, 3)], now: mondayMorning, calendar: c)
        XCTAssertEqual(top.entries.first?.thisWeek, 0.33 * h)
        XCTAssertNil(top.entries.first?.delta, "no completed day yet: never 20 min vs a full day")
        XCTAssertFalse(top.entries.first!.isNewThisWeek)
    }

    func testAppUsedOnlyLaterLastWeekIsNotNew() {
        let top = TopUsage(samples: [s("yt", 14, 1), s("yt", 12, 6)], now: mondayMorning, calendar: c)
        XCTAssertFalse(top.entries.first!.isNewThisWeek, "used last Saturday")
        XCTAssertEqual(top.entries.first?.lastWeekTotal, 6 * h)
    }

    func testLimitAndStableTies() {
        let samples = ["a", "b", "c", "d", "e", "f", "g"].map { s($0, 15, 1) }
        let top = TopUsage(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(top.entries.map(\.key), ["a", "b", "c", "d", "e"], "first seen wins a tie")
        XCTAssertEqual(TopUsage(samples: samples, now: thursday, calendar: c, limit: 2).entries.count, 2)
        XCTAssertEqual(TopUsage(samples: samples, now: thursday, calendar: c, limit: 0).entries.count, 0)
    }

    func testExcludesUnusedFutureAndOutOfWindow() {
        let samples = [s("old", 9, 5), s("zero", 15, 0), s("future", 18, 3), s("before", 6, 3), s("x", 16, 1)]
        let top = TopUsage(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(top.entries.map(\.key), ["x"], "only this-week usage ranks")
        XCTAssertTrue(TopUsage<String>(samples: [], now: thursday, calendar: c).entries.isEmpty)
    }

    func testZeroLastWeekHasNoDeltaAndIsNew() {
        let top = TopUsage(samples: [s("a", 7, 0), s("a", 14, 1)], now: thursday, calendar: c)
        XCTAssertEqual(top.entries.first?.lastWeekSameDays, 0)
        XCTAssertNil(top.entries.first?.delta)
        XCTAssertTrue(top.entries.first!.isNewThisWeek, "0 and missing read the same")
    }

    func testDayIndexAndTodayIndex() {
        XCTAssertEqual(UsageWindow.todayIndex(now: thursday, calendar: c), 3)
        let mon = UsageWindowTests.date(c, 2026, 12, 7)
        XCTAssertEqual(UsageWindow.dayIndex(of: DateInterval(start: mon, duration: 86_400), now: thursday, calendar: c), 0)
        XCTAssertNil(UsageWindow.dayIndex(of: DateInterval(start: mon.addingTimeInterval(-86_400), duration: 86_400),
                                          now: thursday, calendar: c))
        XCTAssertEqual(UsageWindow.dayIndex(of: DateInterval(start: UsageWindowTests.date(c, 2026, 12, 17), duration: 86_400),
                                            now: thursday, calendar: c), 10, "today")
        XCTAssertNil(UsageWindow.dayIndex(of: DateInterval(start: UsageWindowTests.date(c, 2026, 12, 18), duration: 86_400),
                                          now: thursday, calendar: c), "window ends at the start of tomorrow")
    }
}
