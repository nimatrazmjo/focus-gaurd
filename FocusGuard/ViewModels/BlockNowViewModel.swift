import DeviceActivity
import FamilyControls
import Foundation

/// The "Block now" toggle with its commitment lock. Remembers the choice and the lock end in the
/// App Group and lets the shared shield rule (`ScheduledBlockHandler.reconcile`) decide what is
/// shielded, so Block now and the schedule never undo each other. While the lock runs Block now
/// can't be turned off; at the end the `.lockEndExact`/`.lockEnd` monitors (or the next app open) turns it off.
@MainActor
final class BlockNowViewModel: ObservableObject {
    @Published private(set) var isBlocking: Bool
    /// End of the running lock; nil when off or for a Block now started before locks existed.
    @Published private(set) var lockedUntil: Date?
    @Published private(set) var errorMessage: String?

    static let nothingToBlockMessage = "Choose apps or add websites before blocking."
    static let invalidDurationMessage = "Pick between 1 and 365 days."
    static let autoUnblockMessage = "Blocking started, but the automatic end couldn't be scheduled. Open FocusGuard after the end date to unblock."

    private let shields: ScheduledBlockHandler
    private let scheduler: ActivityScheduling
    private let store: AppGroupStore
    private let calendar: () -> Calendar
    private let now: () -> Date

    init(shields: ScheduledBlockHandler, scheduler: ActivityScheduling, store: AppGroupStore,
         calendar: @escaping () -> Calendar = { .autoupdatingCurrent }, now: @escaping () -> Date = Date.init) {
        self.shields = shields
        self.scheduler = scheduler
        self.store = store
        self.calendar = calendar
        self.now = now
        self.isBlocking = store.read(Bool.self, for: .manualBlockActive) ?? false
        self.lockedUntil = shields.manualLockEnd(now: now())
    }

    /// Whether Block now is on at `date` (a lock that has ended counts as off, before the
    /// stored flag is refreshed). Re-reads the stored flag: the monitor extension turns an ended
    /// lock off (flag false, end removed) while the app is open, leaving `isBlocking` stale (#16).
    func isActive(at date: Date) -> Bool {
        guard isBlocking, store.read(Bool.self, for: .manualBlockActive) == true else { return false }
        guard let end = store.read(Date.self, for: .manualBlockUntil) else { return true }
        return date < end
    }

    /// Turns Block now on, locked for `days` days.
    func start(days: Int, selection: FamilyActivitySelection, webDomains: [String]) {
        guard shields.manualLockEnd(now: now()) == nil else { return }   // never shorten a running lock
        errorMessage = nil
        let plan = BlockPlan(selection: selection, webDomains: webDomains)
        guard !plan.isEmpty else {
            errorMessage = Self.nothingToBlockMessage
            return
        }
        guard let end = BlockLock.end(days: days, from: now(), calendar: calendar()) else {
            errorMessage = Self.invalidDurationMessage
            return
        }
        store.write(true, for: .manualBlockActive)
        store.write(end, for: .manualBlockUntil)
        isBlocking = true
        lockedUntil = end
        registerLockEnd(end)
        shields.reconcile(now: now(), calendar: calendar(), plan: plan)
        Log.app.info("block now locked days=\(days)")
    }

    /// Turns Block now off; refused while its lock runs.
    func stop(selection: FamilyActivitySelection, webDomains: [String]) {
        errorMessage = nil
        if let end = shields.manualLockEnd(now: now()) {
            errorMessage = Self.lockedMessage(until: end, calendar: calendar())
            return
        }
        turnOff(plan: BlockPlan(selection: selection, webDomains: webDomains))
    }

    /// Called when the selection or web list changes, so whatever block is active (Block now or
    /// the schedule window) reflects the edit. An edit that leaves nothing to block turns an
    /// unlocked Block now off rather than leaving it on with nothing shielded.
    func targetsChanged(selection: FamilyActivitySelection, webDomains: [String]) {
        // A "nothing to block" hint is stale once targets change; a failed automatic end isn't.
        if errorMessage != Self.autoUnblockMessage || shields.manualLockEnd(now: now()) == nil {
            errorMessage = nil
        }
        let plan = BlockPlan(selection: selection, webDomains: webDomains)
        if isBlocking && plan.isEmpty && shields.manualLockEnd(now: now()) == nil {
            turnOff(plan: plan)
        } else if isBlocking || shields.isScheduleActive(now: now(), calendar: calendar()) {
            shields.reconcile(now: now(), calendar: calendar(), plan: plan)
        }
    }

    /// On every approved launch / foreground: picks up a lock that ended while the app was away
    /// and re-registers the lock-end monitor (a revoke may have dropped it).
    func refresh() {
        errorMessage = nil   // registering below warns again if it still fails
        shields.reconcile(now: now(), calendar: calendar())   // persists an ended lock as off
        isBlocking = store.read(Bool.self, for: .manualBlockActive) ?? false
        lockedUntil = shields.manualLockEnd(now: now())
        if let end = lockedUntil {
            registerLockEnd(end)
        } else {
            scheduler.stopMonitoring(DeviceActivityName.lockEndActivities)
        }
    }

    private func turnOff(plan: BlockPlan) {
        store.write(false, for: .manualBlockActive)
        store.remove(.manualBlockUntil)
        isBlocking = false
        lockedUntil = nil
        scheduler.stopMonitoring(DeviceActivityName.lockEndActivities)
        // OFF inside a schedule window keeps the schedule's shields (reconcile re-applies them).
        shields.reconcile(now: now(), calendar: calendar(), plan: plan)
    }

    private func registerLockEnd(_ end: Date) {
        scheduler.stopMonitoring(DeviceActivityName.lockEndActivities)
        do {
            try scheduler.startMonitoring(.lockEnd, during: BlockLock.endSchedule(for: end, calendar: calendar()))
        } catch {
            Log.app.error("lockEnd monitoring failed: \(String(describing: error), privacy: .public)")
            errorMessage = Self.autoUnblockMessage
        }
        // Exact one-off end, immune to time-zone/DST shifts (#17). The daily check above stays
        // the fallback, so a failure here is only logged.
        do {
            try scheduler.startMonitoring(.lockEndExact, during: BlockLock.exactEndSchedule(for: end, calendar: calendar()))
        } catch {
            Log.app.error("lockEndExact monitoring failed: \(String(describing: error), privacy: .public)")
        }
    }

    nonisolated static func lockedMessage(until end: Date, calendar: Calendar) -> String {
        "Locked until \(dateText(end, calendar: calendar))."
    }

    nonisolated static func dateText(_ date: Date, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = calendar.locale ?? .current
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
