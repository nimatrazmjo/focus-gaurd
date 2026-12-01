import DeviceActivity
import FamilyControls
import Foundation

/// The one rule that decides shields, used by the monitor extension (at schedule boundaries) and
/// by the app (Block now, target edits, schedule save): block iff (Block now is ON or the
/// schedule window is active) AND there is something to block; otherwise clear.
/// Kept tiny: extensions run under tight memory limits.
struct ScheduledBlockHandler {
    let store: AppGroupStore
    let blocker: Blocking
    /// Whether Screen Time access is approved right now. Shields can't be applied without it.
    var isAuthorized: () -> Bool = { ScheduledBlockHandler.systemIsAuthorized }

    func intervalDidStart(_ activity: DeviceActivityName) {
        guard activity == .dailyFocus else { return }
        reconcile(scheduleActive: true)
    }

    func intervalDidEnd(_ activity: DeviceActivityName) {
        guard activity == .dailyFocus else { return }
        reconcile(scheduleActive: false)
    }

    /// Whether "now" is inside the SAVED, enabled schedule.
    func isScheduleActive(now: Date, calendar: Calendar) -> Bool {
        let schedule = store.read(Schedule.self, for: .schedule) ?? .default
        return schedule.isEnabled && schedule.contains(now, calendar: calendar)
    }

    /// For the app. `plan` = the targets the caller holds (defaults to the stored ones).
    func reconcile(now: Date, calendar: Calendar, plan: BlockPlan? = nil) {
        reconcile(scheduleActive: isScheduleActive(now: now, calendar: calendar), plan: plan)
    }

    func reconcile(scheduleActive: Bool, plan: BlockPlan? = nil) {
        guard isAuthorized() else {
            Log.block.fault("reconcile skipped: Screen Time access not approved")
            return
        }
        let manual = store.read(Bool.self, for: .manualBlockActive) ?? false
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
            Log.block.info("reconcile: applying (manual=\(manual), schedule=\(scheduleActive))")
            blocker.apply(plan)
        }
    }

    private func storedPlan() -> BlockPlan {
        let selection = store.read(FamilyActivitySelection.self, for: .selection) ?? FamilyActivitySelection()
        return BlockPlan(selection: selection, webDomains: WebDomainList.load(from: store))
    }

    static var systemIsAuthorized: Bool {
        switch AuthorizationCenter.shared.authorizationStatus {
        case .approved, .approvedWithDataAccess: return true
        case .notDetermined, .denied: return false
        @unknown default: return false
        }
    }
}
