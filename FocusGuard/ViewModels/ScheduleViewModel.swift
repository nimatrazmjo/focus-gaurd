import DeviceActivity
import Foundation

/// Edits and saves the daily schedule. Saving registers it with DeviceActivity (the monitor
/// extension then applies/clears at the boundaries) and reconciles shields for "now", since the
/// boundary callbacks won't fire for the moment we're in.
@MainActor
final class ScheduleViewModel: ObservableObject {
    @Published var isEnabled: Bool
    /// The draft is kept as wall-clock minutes, never as a Date snapshot: a Date taken at launch
    /// would silently shift if the user's time zone (or DST) changes while the app is alive.
    @Published var startMinutes: Int
    @Published var endMinutes: Int
    @Published private(set) var saved: Schedule
    @Published private(set) var errorMessage: String?

    private let scheduler: ActivityScheduling
    private let shields: ScheduledBlockHandler
    private let store: AppGroupStore
    private let currentCalendar: () -> Calendar
    private let now: () -> Date

    /// `calendar` is read on every use (default: autoupdating, follows time-zone changes).
    init(scheduler: ActivityScheduling, shields: ScheduledBlockHandler, store: AppGroupStore,
         calendar: @escaping () -> Calendar = { .autoupdatingCurrent }, now: @escaping () -> Date = Date.init) {
        self.scheduler = scheduler
        self.shields = shields
        self.store = store
        self.currentCalendar = calendar
        self.now = now
        let saved = store.read(Schedule.self, for: .schedule) ?? .default
        self.saved = saved
        self.isEnabled = saved.isEnabled
        self.startMinutes = saved.startMinutes
        self.endMinutes = saved.endMinutes
    }

    private var calendar: Calendar { currentCalendar() }

    /// DatePicker bindings: wall-clock minutes shown as today's time in the CURRENT zone.
    var start: Date {
        get { Self.date(minutes: startMinutes, calendar: calendar, now: now()) }
        set { startMinutes = Self.minutes(of: newValue, calendar: calendar) }
    }

    var end: Date {
        get { Self.date(minutes: endMinutes, calendar: calendar, now: now()) }
        set { endMinutes = Self.minutes(of: newValue, calendar: calendar) }
    }

    var draft: Schedule {
        Schedule(startMinutes: startMinutes, endMinutes: endMinutes, isEnabled: isEnabled)
    }

    var hasChanges: Bool { draft != saved }

    /// Describes the SAVED schedule (what the system will actually do), plus a pending-edit hint.
    var summary: String {
        var text = saved.isEnabled
            ? "Blocks every day \(Self.timeText(saved.startMinutes, calendar: calendar)) – \(Self.timeText(saved.endMinutes, calendar: calendar))\(saved.crossesMidnight ? " (overnight)" : "")."
            : "No schedule is active."
        if hasChanges { text += " Unsaved changes." }
        return text
    }

    nonisolated static func timeText(_ minutes: Int, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = calendar.locale ?? .current
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        let reference = calendar.date(from: DateComponents(year: 2001, month: 1, day: 1,
                                                           hour: minutes / 60, minute: minutes % 60)) ?? Date()
        return formatter.string(from: reference)
    }

    /// End of the running window; nil outside it. Inside, the schedule can't be changed.
    var lockedUntil: Date? {
        saved.isEnabled ? saved.end(ofWindowContaining: now(), calendar: calendar) : nil
    }

    func save() {
        let new = draft
        let old = saved
        if let end = lockedUntil, new != old {
            errorMessage = "The schedule can't be changed during its window. " + BlockNowViewModel.lockedMessage(until: end, calendar: calendar)
            return
        }
        if new.isEnabled {
            if let error = new.validate() {
                errorMessage = Self.message(for: error)
                return
            }
            scheduler.stopMonitoring([.dailyFocus])
            do {
                try scheduler.startMonitoring(.dailyFocus, during: new.deviceActivitySchedule)
            } catch {
                Log.app.error("startMonitoring failed: \(String(describing: error), privacy: .public)")
                errorMessage = Self.message(for: error)
                restore(old)
                return
            }
        } else {
            scheduler.stopMonitoring([.dailyFocus])
        }
        saved = new
        store.write(new, for: .schedule)
        shields.reconcile(now: now(), calendar: calendar)
        errorMessage = nil
        Log.app.info("schedule saved enabled=\(new.isEnabled) start=\(new.startMinutes) end=\(new.endMinutes)")
    }

    /// Called whenever access is (re)approved, including every approved launch: re-registers the
    /// saved schedule (a revoke may have dropped the monitor) and reconciles shields for "now"
    /// (a revoke may have dropped them; Block now and the schedule are kept across a revoke).
    func resume() {
        if saved.isEnabled {
            scheduler.stopMonitoring([.dailyFocus])
            do {
                try scheduler.startMonitoring(.dailyFocus, during: saved.deviceActivitySchedule)
                Log.app.info("schedule re-registered")
                errorMessage = nil
            } catch {
                Log.app.error("re-registering schedule failed: \(String(describing: error), privacy: .public)")
                errorMessage = Self.message(for: error)
            }
        }
        shields.reconcile(now: now(), calendar: calendar)
    }

    /// Re-register the previous schedule after a failed save so monitoring isn't silently lost.
    private func restore(_ old: Schedule) {
        guard old.isEnabled else { return }
        do {
            try scheduler.startMonitoring(.dailyFocus, during: old.deviceActivitySchedule)
        } catch {
            Log.app.error("restoring previous schedule failed: \(String(describing: error), privacy: .public)")
        }
    }

    static func minutes(of date: Date, calendar: Calendar) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    static func date(minutes: Int, calendar: Calendar, now: Date) -> Date {
        calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: now) ?? now
    }

    static func message(for error: Schedule.ValidationError) -> String {
        switch error {
        case .outOfRange: return "Pick a valid start and end time."
        case .sameStartAndEnd: return "Start and end can't be the same time."
        case .tooShort: return "The window must be at least \(Schedule.minimumDurationMinutes) minutes."
        }
    }

    static func message(for error: Error) -> String {
        guard let error = error as? DeviceActivityCenter.MonitoringError else {
            return "The schedule couldn't be saved. Please try again."
        }
        switch error {
        case .unauthorized: return "Screen Time access is needed to schedule blocking."
        case .intervalTooShort: return "The window must be at least \(Schedule.minimumDurationMinutes) minutes."
        case .intervalTooLong: return "The window is too long."
        case .invalidDateComponents: return "Pick a valid start and end time."
        case .excessiveActivities: return "Too many schedules are registered on this device."
        @unknown default: return "The schedule couldn't be saved. Please try again."
        }
    }
}
