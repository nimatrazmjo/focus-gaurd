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
    func apply(_ plan: BlockPlan)
    func clear()
}

/// Applies and clears shields on the named `.focus` store, so clearing never touches other stores.
struct BlockManager: Blocking {
    private let store = ManagedSettingsStore(named: .focus)

    func apply(_ plan: BlockPlan) {
        store.shield.applications = plan.applications.isEmpty ? nil : plan.applications
        store.shield.applicationCategories = plan.categories.isEmpty ? nil : .specific(plan.categories)
        store.shield.webDomains = plan.webDomainTokens.isEmpty ? nil : plan.webDomainTokens
        store.shield.webDomainCategories = plan.categories.isEmpty ? nil : .specific(plan.categories)
        store.webContent.blockedByFilter = plan.filteredDomains.isEmpty
            ? nil
            : .specific(Set(plan.filteredDomains.map { WebDomain(domain: $0) }))
        // Escape hatches while blocking: deleting FocusGuard would drop the shields, and moving
        // the clock forward would end a lock early. clearAllSettings() lifts both.
        store.application.denyAppRemoval = true
        store.dateAndTime.requireAutomaticDateAndTime = true
        Log.block.info("applied apps=\(plan.applications.count) categories=\(plan.categories.count) webTokens=\(plan.webDomainTokens.count) domains=\(plan.filteredDomains.count)")
    }

    func clear() {
        store.clearAllSettings()
        Log.block.info("cleared")
    }
}
