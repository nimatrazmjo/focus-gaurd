import FamilyControls
import Foundation

/// The "Block now" toggle: applies or clears shields immediately and remembers the choice in
/// the App Group (the shields themselves persist in the system store across launches).
@MainActor
final class BlockNowViewModel: ObservableObject {
    @Published private(set) var isBlocking: Bool
    @Published private(set) var errorMessage: String?

    static let nothingToBlockMessage = "Choose apps or add websites before blocking."

    private let blocker: Blocking
    private let store: AppGroupStore

    init(blocker: Blocking, store: AppGroupStore) {
        self.blocker = blocker
        self.store = store
        self.isBlocking = store.read(Bool.self, for: .manualBlockActive) ?? false
    }

    func setBlocking(_ on: Bool, selection: FamilyActivitySelection, webDomains: [String]) {
        errorMessage = nil
        if on {
            let plan = BlockPlan(selection: selection, webDomains: webDomains)
            guard !plan.isEmpty else {
                errorMessage = Self.nothingToBlockMessage
                return
            }
            blocker.apply(plan)
        } else {
            blocker.clear()
        }
        isBlocking = on
        store.write(on, for: .manualBlockActive)
    }

    /// Called when the selection or web list changes, so an active block reflects the edit.
    /// An edit that leaves nothing to block turns the block off rather than leaving stale shields.
    func targetsChanged(selection: FamilyActivitySelection, webDomains: [String]) {
        errorMessage = nil   // a "nothing to block" hint is stale once targets change
        guard isBlocking else { return }
        let plan = BlockPlan(selection: selection, webDomains: webDomains)
        if plan.isEmpty {
            setBlocking(false, selection: selection, webDomains: webDomains)
        } else {
            blocker.apply(plan)
        }
    }
}
