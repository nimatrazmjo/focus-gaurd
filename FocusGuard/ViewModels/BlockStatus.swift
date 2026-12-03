import Foundation

/// What FocusGuard is doing right now and when the schedule next starts. Pure: derived from the
/// saved state and the clock, so the view can recompute it every minute.
struct BlockStatus: Equatable {
    enum Active: Equatable {
        case off
        /// "Block now" is on (it wins over the schedule: it stays on past the window's end);
        /// `until` = lock end (nil for a Block now started before locks existed).
        case manual(until: Date?)
        /// Inside the saved window; shields clear at `untilMinutes`.
        case scheduled(untilMinutes: Int)
        /// Inside the window but nothing is selected, so the monitor has nothing to shield.
        case scheduledWithNothingSelected
    }

    enum Day: Equatable { case today, tomorrow }

    struct Window: Equatable {
        let day: Day
        let startMinutes: Int
        let endMinutes: Int
    }

    let active: Active
    /// Next time the schedule STARTS; nil when no schedule is enabled.
    let nextWindow: Window?
    private let calendar: Calendar

    init(manualBlock: Bool, manualUntil: Date? = nil, hasTargets: Bool, schedule: Schedule, now: Date, calendar: Calendar) {
        self.calendar = calendar
        let inside = schedule.isEnabled && schedule.contains(now, calendar: calendar)
        if manualBlock {
            active = .manual(until: manualUntil)
        } else if inside {
            active = hasTargets ? .scheduled(untilMinutes: schedule.endMinutes) : .scheduledWithNothingSelected
        } else {
            active = .off
        }
        guard schedule.isEnabled else {
            nextWindow = nil
            return
        }
        let parts = calendar.dateComponents([.hour, .minute], from: now)
        let minute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        nextWindow = Window(day: minute < schedule.startMinutes ? .today : .tomorrow,
                            startMinutes: schedule.startMinutes, endMinutes: schedule.endMinutes)
    }

    var isBlocking: Bool {
        switch active {
        case .manual, .scheduled: return true
        case .off, .scheduledWithNothingSelected: return false
        }
    }

    var activeText: String {
        switch active {
        case .off: return "Not blocking"
        case .manual(nil): return "Blocking now (Block now is on)"
        case .manual(let end?): return "Blocking now until \(BlockNowViewModel.dateText(end, calendar: calendar)) (locked)"
        case .scheduled(let end): return "Blocking now until \(time(end)) (schedule)"
        case .scheduledWithNothingSelected: return "Schedule is on, but nothing is selected to block"
        }
    }

    var nextWindowText: String {
        guard let window = nextWindow else { return "No schedule" }
        let day = window.day == .today ? "Today" : "Tomorrow"
        return "\(day) \(time(window.startMinutes)) – \(time(window.endMinutes))"
    }

    private func time(_ minutes: Int) -> String {
        ScheduleViewModel.timeText(minutes, calendar: calendar)
    }
}
