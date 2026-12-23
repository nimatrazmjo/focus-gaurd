import XCTest

final class TopUsageTests: XCTestCase {
    private let c = UsageWindowTests.calendar()   // UTC, Monday first
    private let h: TimeInterval = 3600
    /// Thursday 2026-12-17 14:00: this week Mon 14 … today Thu 17; last week Mon 7 … Sun 13.
    private var thursday: Date { UsageWindowTests.date(c, 2026, 12, 17, 14) }

    private func s(_ key: String, _ day: Int, _ hours: Double) -> (key: String, sample: UsageSample) {
        let start = UsageWindowTests.date(c, 2026, 12, day)
        return (key, UsageSample(interval: DateInterval(start: start, end: c.date(byAdding: .day, value: 1, to: start)!),
                                 duration: hours * h))
    }

    func testRankingAndLikeForLike() {
        let samples = [s("ig", 14, 2), s("ig", 17, 1), s("fb", 15, 1), s("yt", 16, 4),
                       s("ig", 7, 1), s("ig", 10, 1), s("ig", 11, 9),   // last Fri: after today's weekday → ignored
                       s("fb", 8, 2)]
        let top = TopUsage(samples: samples, now: thursday, calendar: c)
        XCTAssertEqual(top.entries.map(\.key), ["yt", "ig", "fb"])
        XCTAssertEqual(top.entries[1].thisWeek, 3 * h)
        XCTAssertEqual(top.entries[1].lastWeek, 2 * h, "Mon–Thu of last week only")
        XCTAssertEqual(top.entries[1].delta!, 0.5, accuracy: 1e-9)
        XCTAssertNil(top.entries[0].lastWeek, "no data last week")
        XCTAssertNil(top.entries[0].delta)
        XCTAssertEqual(top.entries[2].delta!, -0.5, accuracy: 1e-9)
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

    func testZeroLastWeekHasNoDelta() {
        let top = TopUsage(samples: [s("a", 7, 0), s("a", 14, 1)], now: thursday, calendar: c)
        XCTAssertEqual(top.entries.first?.lastWeek, 0)
        XCTAssertNil(top.entries.first?.delta)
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
