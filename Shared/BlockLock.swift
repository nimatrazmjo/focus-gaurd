import DeviceActivity
import Foundation

/// Block-now commitment lock: how long, when it ends, and the daily monitor that ends it.
enum BlockLock {
    static let dayRange = 1...365
    /// DeviceActivity's shortest allowed interval.
    static let endIntervalMinutes = 15

    /// End of a lock started at `now`, on a whole minute so the `.lockEnd` boundary (which fires
    /// on whole minutes) is never a few seconds early. Nil when `days` is out of range.
    static func end(days: Int, from now: Date, calendar: Calendar) -> Date? {
        guard dayRange.contains(days),
              let minute = calendar.dateInterval(of: .minute, for: now)?.start else { return nil }
        return calendar.date(byAdding: .day, value: days, to: minute)
    }

    /// Daily interval starting at the end's time of day. A single interval can't span a year,
    /// so it repeats daily; each boundary re-checks the stored end (expired → Block now off).
    static func endSchedule(for end: Date, calendar: Calendar) -> DeviceActivitySchedule {
        let parts = calendar.dateComponents([.hour, .minute], from: end)
        let start = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        let stop = (start + endIntervalMinutes) % Schedule.minutesPerDay
        return DeviceActivitySchedule(
            intervalStart: DateComponents(hour: start / 60, minute: start % 60),
            intervalEnd: DateComponents(hour: stop / 60, minute: stop % 60),
            repeats: true
        )
    }

    /// One-off interval at the exact end instant. Carries the full date plus calendar and time
    /// zone, so a time-zone change or DST shift can't move it the way it moves the daily
    /// `endSchedule`, whose hour/minute are read in the device's current zone (#17).
    static func exactEndSchedule(for end: Date, calendar: Calendar) -> DeviceActivitySchedule {
        let units: Set<Calendar.Component> = [.calendar, .timeZone, .year, .month, .day, .hour, .minute]
        return DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(units, from: end),
            intervalEnd: calendar.dateComponents(units, from: end.addingTimeInterval(TimeInterval(endIntervalMinutes * 60))),
            repeats: false
        )
    }
}
