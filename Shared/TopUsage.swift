import Foundation

/// Top items (apps) this week vs the same days last week. Generic over the key so tests can use
/// strings; the report extension uses `Application`.
struct TopUsage<Key: Hashable>: Equatable {
    struct Entry: Equatable {
        let key: Key
        /// This week so far, today included.
        let thisWeek: TimeInterval
        /// Same weekdays of last week (first day … today's weekday); nil = no data.
        let lastWeek: TimeInterval?

        /// nil without a base (no data or 0 last week).
        var delta: Double? {
            guard let lastWeek, lastWeek > 0 else { return nil }
            return (thisWeek - lastWeek) / lastWeek
        }
    }

    /// At most `limit`, most used first; ties keep first-seen order.
    let entries: [Entry]

    init(samples: [(key: Key, sample: UsageSample)], now: Date, calendar: Calendar, limit: Int = 5) {
        let today = UsageWindow.todayIndex(now: now, calendar: calendar)
        var order: [Key] = []
        var this: [Key: TimeInterval] = [:]
        var last: [Key: TimeInterval] = [:]
        for (key, sample) in samples {
            guard let day = UsageWindow.dayIndex(of: sample.interval, now: now, calendar: calendar) else { continue }
            let inThisWeek = day >= 7 && day - 7 <= today
            let inLastWeek = day < 7 && day <= today   // same weekdays only: like for like
            guard inThisWeek || inLastWeek else { continue }
            if this[key] == nil && last[key] == nil { order.append(key) }
            if inThisWeek { this[key, default: 0] += max(sample.duration, 0) }
            else { last[key, default: 0] += max(sample.duration, 0) }
        }
        let ranked = order.enumerated()
            .filter { (this[$0.element] ?? 0) > 0 }
            .sorted { a, b in
                let (x, y) = (this[a.element] ?? 0, this[b.element] ?? 0)
                return x != y ? x > y : a.offset < b.offset
            }
        entries = ranked.prefix(max(limit, 0)).map { Entry(key: $0.element, thisWeek: this[$0.element] ?? 0, lastWeek: last[$0.element]) }
    }
}
