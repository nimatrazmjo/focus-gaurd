import FamilyControls
import Foundation

/// The "Block now" toggle. Remembers the choice in the App Group and lets the shared shield rule
/// (`ScheduledBlockHandler.reconcile`) decide what is shielded, so Block now and the schedule
/// never undo each other (the shields themselves persist in the system store across launches).
@MainActor
final class BlockNowViewModel: ObservableObject {
    @Published private(set) var isBlocking: Bool
    @Published private(set) var errorMessage: String?

    static let nothingToBlockMessage = "Choose apps or add websites before blocking."

    private let shields: ScheduledBlockHandler
    private let store: AppGroupStore
    private let calendar: () -> Calendar
    private let now: () -> Date

    init(shields: ScheduledBlockHandler, store: AppGroupStore,
         calendar: @escaping () -> Calendar = { .autoupdatingCurrent }, now: @escaping () -> Date = Date.init) {
        self.shields = shields
        self.store = store
        self.calendar = calendar
        self.now = now
        self.isBlocking = store.read(Bool.self, for: .manualBlockActive) ?? false
    }

    func setBlocking(_ on: Bool, selection: FamilyActivitySelection, webDomains: [String]) {
        errorMessage = nil
        let plan = BlockPlan(selection: selection, webDomains: webDomains)
        if on && plan.isEmpty {
            errorMessage = Self.nothingToBlockMessage
            return
        }
        isBlocking = on
        store.write(on, for: .manualBlockActive)
        // OFF inside a schedule window keeps the schedule's shields (reconcile re-applies them).
        shields.reconcile(now: now(), calendar: calendar(), plan: plan)
    }

    /// Called when the selection or web list changes, so whatever block is active (Block now or
    /// the schedule window) reflects the edit. An edit that leaves nothing to block turns Block
    /// now off rather than leaving it on with nothing shielded.
    func targetsChanged(selection: FamilyActivitySelection, webDomains: [String]) {
        errorMessage = nil   // a "nothing to block" hint is stale once targets change
        let plan = BlockPlan(selection: selection, webDomains: webDomains)
        if isBlocking && plan.isEmpty {
            setBlocking(false, selection: selection, webDomains: webDomains)
        } else if isBlocking || shields.isScheduleActive(now: now(), calendar: calendar()) {
            shields.reconcile(now: now(), calendar: calendar(), plan: plan)
        }
    }

    /// Screen Time access was revoked: iOS drops the app's shields, so Block now must not claim
    /// to be on. The saved schedule is kept and resumes on re-approval.
    func accessLost() {
        guard isBlocking else { return }
        Log.app.info("access lost: turning Block now off")
        isBlocking = false
        store.write(false, for: .manualBlockActive)
        shields.blocker.clear()
    }
}
