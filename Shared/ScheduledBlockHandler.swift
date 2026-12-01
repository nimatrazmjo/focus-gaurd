import DeviceActivity
import FamilyControls

/// What the monitor extension does at schedule boundaries. Lives in Shared so it is unit-tested
/// and the app can reuse it when a schedule is saved while already inside the window.
/// Kept tiny: extensions run under tight memory limits.
struct ScheduledBlockHandler {
    let store: AppGroupStore
    let blocker: Blocking

    func intervalDidStart(_ activity: DeviceActivityName) {
        guard activity == .dailyFocus else { return }
        let selection = store.read(FamilyActivitySelection.self, for: .selection) ?? FamilyActivitySelection()
        let plan = BlockPlan(selection: selection, webDomains: WebDomainList.load(from: store))
        guard !plan.isEmpty else {
            Log.monitor.info("schedule start: nothing selected, skipping")
            return
        }
        blocker.apply(plan)
    }

    func intervalDidEnd(_ activity: DeviceActivityName) {
        guard activity == .dailyFocus else { return }
        // A manual "Block now" shares the store; ending the schedule must not lift it.
        if store.read(Bool.self, for: .manualBlockActive) == true {
            Log.monitor.info("schedule end: manual block active, keeping shields")
            return
        }
        blocker.clear()
    }
}
