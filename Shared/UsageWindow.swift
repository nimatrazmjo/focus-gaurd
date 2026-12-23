import DeviceActivity
import Foundation

/// Date ranges + report filter for the usage screen. Day-granular on purpose: the filter stays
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
}
