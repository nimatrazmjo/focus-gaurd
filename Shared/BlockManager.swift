import ManagedSettings

/// Applies and clears shields on the named `.focus` store. Apply logic arrives in Phase 03 (F005).
struct BlockManager {
    private let store = ManagedSettingsStore(named: .focus)

    func clear() {
        store.clearAllSettings()
        Log.block.info("cleared")
    }
}
