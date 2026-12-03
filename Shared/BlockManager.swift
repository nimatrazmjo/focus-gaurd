import FamilyControls
import ManagedSettings

/// What to shield, derived from the user's picker selection + web-domain list. Pure, so the
/// mapping is testable without touching the system store.
struct BlockPlan: Equatable {
    let applications: Set<ApplicationToken>
    let categories: Set<ActivityCategoryToken>
    let webDomainTokens: Set<WebDomainToken>
    let filteredDomains: Set<String>

    var isEmpty: Bool {
        applications.isEmpty && categories.isEmpty && webDomainTokens.isEmpty && filteredDomains.isEmpty
    }

    init(selection: FamilyActivitySelection, webDomains: [String]) {
        applications = selection.applicationTokens
        categories = selection.categoryTokens
        webDomainTokens = selection.webDomainTokens
        filteredDomains = Set(webDomains)
    }
}

/// Seam over the system store so view models (and later the monitor extension) are testable.
protocol Blocking {
    /// `locked` = a Block now commitment lock is running; only then are escape hatches closed.
    func apply(_ plan: BlockPlan, locked: Bool)
    func clear()
}

/// Applies and clears shields on the named `.focus` store, so clearing never touches other stores.
struct BlockManager: Blocking {
    private let store = ManagedSettingsStore(named: .focus)

    func apply(_ plan: BlockPlan, locked: Bool) {
        store.shield.applications = plan.applications.isEmpty ? nil : plan.applications
        store.shield.applicationCategories = plan.categories.isEmpty ? nil : .specific(plan.categories)
        store.shield.webDomains = plan.webDomainTokens.isEmpty ? nil : plan.webDomainTokens
        store.shield.webDomainCategories = plan.categories.isEmpty ? nil : .specific(plan.categories)
        store.webContent.blockedByFilter = plan.filteredDomains.isEmpty
            ? nil
            : .specific(Set(plan.filteredDomains.map { WebDomain(domain: $0) }))
        // Escape hatches, closed only while a commitment lock runs (#18): deleting FocusGuard
        // would drop the shields, and moving the clock forward would end the lock early. A plain
        // schedule window leaves both alone (nil = no restriction). clearAllSettings() lifts both.
        store.application.denyAppRemoval = locked ? true : nil
        store.dateAndTime.requireAutomaticDateAndTime = locked ? true : nil
        Log.block.info("applied locked=\(locked) apps=\(plan.applications.count) categories=\(plan.categories.count) webTokens=\(plan.webDomainTokens.count) domains=\(plan.filteredDomains.count)")
    }

    func clear() {
        store.clearAllSettings()
        Log.block.info("cleared")
    }
}
