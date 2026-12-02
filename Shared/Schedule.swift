import DeviceActivity
import Foundation

/// Daily block window, stored as minutes since midnight. End before start = overnight window.
struct Schedule: Codable, Equatable {
    var startMinutes: Int
    var endMinutes: Int
    var isEnabled: Bool

    static let `default` = Schedule(startMinutes: 9 * 60, endMinutes: 17 * 60, isEnabled: false)
    /// DeviceActivity rejects shorter intervals (`MonitoringError.intervalTooShort`).
    static let minimumDurationMinutes = 15
    static let minutesPerDay = 24 * 60

    enum ValidationError: Error, Equatable {
        case outOfRange
        case sameStartAndEnd
        case tooShort
    }

    var crossesMidnight: Bool { endMinutes < startMinutes }

    var durationMinutes: Int {
        (endMinutes - startMinutes + Self.minutesPerDay) % Self.minutesPerDay
    }

    func validate() -> ValidationError? {
        let range = 0..<Self.minutesPerDay
        guard range.contains(startMinutes), range.contains(endMinutes) else { return .outOfRange }
        guard startMinutes != endMinutes else { return .sameStartAndEnd }
        guard durationMinutes >= Self.minimumDurationMinutes else { return .tooShort }
        return nil
    }

    var deviceActivitySchedule: DeviceActivitySchedule {
        DeviceActivitySchedule(
            intervalStart: DateComponents(hour: startMinutes / 60, minute: startMinutes % 60),
            intervalEnd: DateComponents(hour: endMinutes / 60, minute: endMinutes % 60),
            repeats: true
        )
    }

    /// Whether `date` falls inside the window (start inclusive, end exclusive).
    func contains(_ date: Date, calendar: Calendar) -> Bool {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        let minute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        return crossesMidnight
            ? minute >= startMinutes || minute < endMinutes
            : minute >= startMinutes && minute < endMinutes
    }

    /// When the window that contains `date` ends; nil when `date` is outside the window.
    func end(ofWindowContaining date: Date, calendar: Calendar) -> Date? {
        guard contains(date, calendar: calendar),
              let today = calendar.date(bySettingHour: endMinutes / 60, minute: endMinutes % 60,
                                        second: 0, of: date) else { return nil }
        return today > date ? today : calendar.date(byAdding: .day, value: 1, to: today)
    }
}
