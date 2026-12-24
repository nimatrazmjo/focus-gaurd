import Foundation

/// Today's usage by hour of the day (0–23). `nil` = no data for that hour (not the same as 0).
struct UsageHours: Equatable {
    struct Hour: Equatable {
        let hour: Int
        let duration: TimeInterval?
        let isCurrent: Bool
        let isFuture: Bool
    }

    /// Always 24.
    let hours: [Hour]
    let currentHour: Int

    var total: TimeInterval { hours.compactMap(\.duration).reduce(0, +) }
    var hasData: Bool { hours.contains { $0.duration != nil } }
    /// Busiest past/current hour, earliest on ties; nil without usage.
    var peak: Hour? {
        var best: Hour?
        for hour in hours {
            guard let duration = hour.duration, duration > 0 else { continue }
            if duration > (best?.duration ?? 0) { best = hour }   // strict: earliest hour keeps a tie
        }
        return best
    }

    /// Buckets by the hour a segment starts, on `calendar`. Only segments starting today count.
    /// A 25 h fall-back day sums its repeated hour; a 23 h spring-forward day has one hour empty.
    init(samples: [UsageSample], now: Date, calendar: Calendar) {
        let today = UsageWindow.todayInterval(now: now, calendar: calendar)
        let current = calendar.component(.hour, from: now)
        var buckets = [TimeInterval?](repeating: nil, count: 24)
        for sample in samples where sample.interval.start >= today.start && sample.interval.start < today.end {
            let hour = calendar.component(.hour, from: sample.interval.start)
            buckets[hour] = (buckets[hour] ?? 0) + max(sample.duration, 0)
        }
        hours = (0..<24).map { h in
            Hour(hour: h, duration: h > current ? nil : buckets[h], isCurrent: h == current, isFuture: h > current)
        }
        currentHour = current
    }
}
