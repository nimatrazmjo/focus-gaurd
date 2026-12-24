import DeviceActivity
import Foundation

/// Date ranges + report filter for the usage reports. Day-granular on purpose: the filter stays
/// equal all day, so the report isn't re-queried on every render.
enum UsageWindow {
    /// First moment of the locale week (`calendar.firstWeekday`) containing `date`.
    static func weekStart(for date: Date, calendar: Calendar) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    /// First day of LAST week → start of tomorrow (about 14 days; calendar arithmetic, DST safe).
    static func comparisonInterval(now: Date, calendar: Calendar) -> DateInterval {
        let thisWeek = weekStart(for: now, calendar: calendar)
        let lastWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: thisWeek) ?? thisWeek
        return DateInterval(start: lastWeek, end: startOfTomorrow(now: now, calendar: calendar))
    }

    static func startOfTomorrow(now: Date, calendar: Calendar) -> Date {
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: 1, to: today) ?? today.addingTimeInterval(86_400)
    }

    /// Start of today → start of tomorrow.
    static func todayInterval(now: Date, calendar: Calendar) -> DateInterval {
        DateInterval(start: calendar.startOfDay(for: now), end: startOfTomorrow(now: now, calendar: calendar))
    }

    /// Hourly segments for today, this iPhone only (day-stable like `filter`).
    static func todayFilter(now: Date, calendar: Calendar) -> DeviceActivityFilter {
        DeviceActivityFilter(segment: .hourly(during: todayInterval(now: now, calendar: calendar)),
                             users: .all, devices: .init([.iPhone]))
    }

    /// Daily segments for both weeks, this iPhone only. `.individual` auth: `.children` is empty.
    static func filter(now: Date, calendar: Calendar) -> DeviceActivityFilter {
        DeviceActivityFilter(segment: .daily(during: comparisonInterval(now: now, calendar: calendar)),
                             users: .all, devices: .init([.iPhone]))
    }

    /// Day of the comparison window a segment belongs to: 0–6 last week, 7–13 this week; nil
    /// outside. Bucketed by midpoint: a time-zone change of under 12 h shifts a segment's edges
    /// but not its day (exactly 12 h is ambiguous for any rule: the midpoint lands on midnight).
    static func dayIndex(of interval: DateInterval, now: Date, calendar: Calendar) -> Int? {
        let window = comparisonInterval(now: now, calendar: calendar)
        let mid = interval.start.addingTimeInterval(interval.duration / 2)
        guard mid >= window.start, mid < window.end,
              let day = days(from: window.start, to: mid, calendar: calendar), (0..<14).contains(day) else { return nil }
        return day
    }

    /// Today's position in this week, 0–6 (locale order).
    static func todayIndex(now: Date, calendar: Calendar) -> Int {
        let offset = days(from: comparisonInterval(now: now, calendar: calendar).start, to: now, calendar: calendar) ?? 7
        return min(max(offset - 7, 0), 6)
    }

    /// Whole calendar days between two days' starts (never ±86 400 s: DST days are 23/25 h).
    private static func days(from start: Date, to date: Date, calendar: Calendar) -> Int? {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: date)).day
    }
}
