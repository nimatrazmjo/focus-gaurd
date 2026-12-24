import Foundation

/// Top items (apps) this week vs last week. Generic over the key so tests can use strings; the
/// report extension uses `Application`.
struct TopUsage<Key: Hashable>: Equatable {
    struct Entry: Equatable {
        let key: Key
        /// This week so far, today included (the ranking).
        let thisWeek: TimeInterval
        /// This week's completed days (before today).
        let thisWeekCompleted: TimeInterval
        /// The same completed weekdays of last week; nil = no data on those days.
        let lastWeekSameDays: TimeInterval?
        /// All of last week (0 = not used last week).
        let lastWeekTotal: TimeInterval

        /// Completed days vs the same days last week (today is partial, so it never counts —
        /// as in UsageComparison); nil on the week's first day or without a base.
        var delta: Double? {
            guard let before = lastWeekSameDays, before > 0 else { return nil }
            return (thisWeekCompleted - before) / before
        }

        var isNewThisWeek: Bool { lastWeekTotal <= 0 }
    }

    /// At most `limit`, most used this week first; ties keep first-seen order.
    let entries: [Entry]

    init(samples: [(key: Key, sample: UsageSample)], now: Date, calendar: Calendar, limit: Int = 5) {
        let today = UsageWindow.todayIndex(now: now, calendar: calendar)
        var order: [Key] = []
        var this: [Key: TimeInterval] = [:], thisDone: [Key: TimeInterval] = [:]
        var lastSame: [Key: TimeInterval] = [:], lastAll: [Key: TimeInterval] = [:]
        for (key, sample) in samples {
            guard let day = UsageWindow.dayIndex(of: sample.interval, now: now, calendar: calendar) else { continue }
            let weekday = day % 7
            if day >= 7 && weekday > today { continue }   // future (not in the window anyway)
            if this[key] == nil && lastAll[key] == nil { order.append(key) }
            let duration = max(sample.duration, 0)
            if day >= 7 {
                this[key, default: 0] += duration
                if weekday < today { thisDone[key, default: 0] += duration }
            } else {
                lastAll[key, default: 0] += duration
                if weekday < today { lastSame[key, default: 0] += duration }
            }
        }
        let ranked = order.enumerated()
            .filter { (this[$0.element] ?? 0) > 0 }
            .sorted { a, b in
                let (x, y) = (this[a.element] ?? 0, this[b.element] ?? 0)
                return x != y ? x > y : a.offset < b.offset
            }
        entries = ranked.prefix(max(limit, 0)).map { item in
            let key = item.element
            return Entry(key: key, thisWeek: this[key] ?? 0, thisWeekCompleted: thisDone[key] ?? 0,
                         lastWeekSameDays: lastSame[key], lastWeekTotal: lastAll[key] ?? 0)
        }
    }
}
