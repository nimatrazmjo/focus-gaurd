import Foundation

/// One activity segment as the report extension reads it (plain values, so tests can build them).
struct UsageSample: Equatable {
    let interval: DateInterval
    let duration: TimeInterval
}

/// This week vs last week, per weekday in locale order.
/// `nil` = no data for that day (not the same as 0).
struct UsageComparison: Equatable {
    struct Day: Equatable {
        /// `Calendar` weekday (1 = Sunday … 7 = Saturday).
        let weekday: Int
        let symbol: String
        let thisWeek: TimeInterval?
        let lastWeek: TimeInterval?
        let isToday: Bool
        let isFuture: Bool
    }

    /// Always 7, starting at `calendar.firstWeekday`.
    let days: [Day]
    let todayIndex: Int

    var today: Day { days[todayIndex] }

    /// Completed days (before today) with data in BOTH weeks: like for like, so a day missing
    /// from one week (phone off, new device) can't flip the comparison.
    var pairedDayCount: Int { pairedDays.count }
    var completedDayCount: Int { days[..<todayIndex].filter { $0.thisWeek != nil }.count }
    private var pairedDays: [Day] { days[..<todayIndex].filter { $0.thisWeek != nil && $0.lastWeek != nil } }
    /// This week's daily average over `pairedDays`.
    var thisWeekAverage: TimeInterval? { Self.mean(pairedDays.compactMap(\.thisWeek)) }
    /// Last week's daily average over the same weekdays.
    var lastWeekSameSpanAverage: TimeInterval? { Self.mean(pairedDays.compactMap(\.lastWeek)) }
    /// This week's completed days with data, paired or not: the headline when last week has no
    /// data to compare with (new device, Screen Time just turned on).
    var thisWeekCompletedAverage: TimeInterval? { Self.mean(days[..<todayIndex].compactMap(\.thisWeek)) }
    /// All of last week's days with data (the chart's reference line).
    var lastWeekAverage: TimeInterval? { Self.mean(days.compactMap(\.lastWeek)) }

    /// Change of this week's daily average vs last week's same days; nil without a base.
    var delta: Double? {
        guard let now = thisWeekAverage, let before = lastWeekSameSpanAverage, before > 0 else { return nil }
        return (now - before) / before
    }

    var hasData: Bool { days.contains { $0.thisWeek != nil || $0.lastWeek != nil } }

    init(samples: [UsageSample], now: Date, calendar: Calendar) {
        let window = UsageWindow.comparisonInterval(now: now, calendar: calendar)
        let lastWeekStart = window.start
        let todayOffset = Self.dayOffset(from: lastWeekStart, to: now, calendar: calendar) ?? 7
        let todayIndex = min(max(todayOffset - 7, 0), 6)

        // Bucket by midpoint: a time-zone change of under 12 h shifts a segment's edges but not
        // its day (exactly 12 h is ambiguous for any rule: the midpoint lands on midnight).
        var buckets = [TimeInterval?](repeating: nil, count: 14)
        for sample in samples {
            let mid = sample.interval.start.addingTimeInterval(sample.interval.duration / 2)
            guard window.contains(mid), mid < window.end,
                  let offset = Self.dayOffset(from: lastWeekStart, to: mid, calendar: calendar),
                  (0..<14).contains(offset) else { continue }
            buckets[offset] = (buckets[offset] ?? 0) + max(sample.duration, 0)
        }

        let symbols = calendar.shortWeekdaySymbols
        days = (0..<7).map { i in
            let weekday = (calendar.firstWeekday - 1 + i) % 7 + 1
            let isFuture = i > todayIndex
            return Day(weekday: weekday, symbol: symbols[weekday - 1],
                       thisWeek: isFuture ? nil : buckets[7 + i], lastWeek: buckets[i],
                       isToday: i == todayIndex, isFuture: isFuture)
        }
        self.todayIndex = todayIndex
    }

    /// Whole calendar days between two days' starts (never ±86 400 s: DST days are 23/25 h).
    private static func dayOffset(from start: Date, to date: Date, calendar: Calendar) -> Int? {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: start),
                                to: calendar.startOfDay(for: date)).day
    }

    private static func mean(_ values: [TimeInterval]) -> TimeInterval? {
        values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }
}
