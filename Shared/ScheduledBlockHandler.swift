import DeviceActivity
import FamilyControls
import Foundation

/// The one rule that decides shields, used by the monitor extension (at schedule and lock-end
/// boundaries) and by the app (Block now, target edits, schedule save): block iff (Block now is
/// ON and its lock hasn't ended, or the schedule window is active) AND there is something to
/// block; otherwise clear. An ended lock turns Block now off (auto-unblock).
/// Never gated on AuthorizationCenter: its status can be stale in a freshly launched extension,
/// and applying without access is harmless (DECISIONS F010).
/// Kept tiny: extensions run under tight memory limits.
struct ScheduledBlockHandler {
    let store: AppGroupStore
    let blocker: Blocking

    func intervalDidStart(_ activity: DeviceActivityName, now: Date = Date(), calendar: Calendar = .autoupdatingCurrent) {
        switch activity {
        case .dailyFocus: reconcile(scheduleActive: true, now: now)
        case .lockEnd, .lockEndExact: reconcile(now: now, calendar: calendar)
        default: return
        }
    }

    func intervalDidEnd(_ activity: DeviceActivityName, now: Date = Date(), calendar: Calendar = .autoupdatingCurrent) {
        switch activity {
        case .dailyFocus: reconcile(scheduleActive: false, now: now)
        case .lockEnd, .lockEndExact: reconcile(now: now, calendar: calendar)
        default: return
        }
    }

    /// Whether "now" is inside the SAVED, enabled schedule.
    func isScheduleActive(now: Date, calendar: Calendar) -> Bool {
        let schedule = store.read(Schedule.self, for: .schedule) ?? .default
        return schedule.isEnabled && schedule.contains(now, calendar: calendar)
    }

    /// Block now's lock end while it is still running; nil when off, ended, or started without one.
    func manualLockEnd(now: Date) -> Date? {
        guard store.read(Bool.self, for: .manualBlockActive) == true,
              let end = store.read(Date.self, for: .manualBlockUntil), now < end else { return nil }
        return end
    }

    /// Until when nothing may be unblocked or removed: the later of the Block now lock and the
    /// current schedule window. Nil = not locked.
    func lockedUntil(now: Date, calendar: Calendar) -> Date? {
        let schedule = store.read(Schedule.self, for: .schedule) ?? .default
        let window = schedule.isEnabled ? schedule.end(ofWindowContaining: now, calendar: calendar) : nil
        return [manualLockEnd(now: now), window].compactMap { $0 }.max()
    }

    /// For the app. `plan` = the targets the caller holds (defaults to the stored ones).
    func reconcile(now: Date, calendar: Calendar, plan: BlockPlan? = nil) {
        reconcile(scheduleActive: isScheduleActive(now: now, calendar: calendar), plan: plan, now: now)
    }

    func reconcile(scheduleActive: Bool, plan: BlockPlan? = nil, now: Date = Date()) {
        let manual = isManualActive(now: now)
        guard manual || scheduleActive else {
            Log.block.info("reconcile: no block active, clearing")
            blocker.clear()
            return
        }
        let plan = plan ?? storedPlan()
        if plan.isEmpty {
            Log.block.info("reconcile: nothing selected, clearing")
            blocker.clear()
        } else {
            let locked = manualLockEnd(now: now) != nil
            Log.block.info("reconcile: applying (manual=\(manual), schedule=\(scheduleActive), locked=\(locked))")
            blocker.apply(plan, locked: locked)
        }
    }

    /// Block now's flag, turned off (and persisted) once its lock has ended.
    private func isManualActive(now: Date) -> Bool {
        guard store.read(Bool.self, for: .manualBlockActive) == true else { return false }
        guard let end = store.read(Date.self, for: .manualBlockUntil) else { return true }
        guard now >= end else { return true }
        Log.block.info("lock ended, turning Block now off")
        store.write(false, for: .manualBlockActive)
        store.remove(.manualBlockUntil)
        return false
    }

    private func storedPlan() -> BlockPlan {
        let selection = store.read(FamilyActivitySelection.self, for: .selection) ?? FamilyActivitySelection()
        return BlockPlan(selection: selection, webDomains: WebDomainList.load(from: store))
    }
}
