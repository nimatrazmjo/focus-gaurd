import SwiftUI

@main
struct FocusGuardApp: App {
    /// Composition root: the only place system clients and the shared store are wired up.
    @StateObject private var auth = AuthorizationViewModel(
        client: SystemAuthorizationClient(),
        store: .shared
    )
    @StateObject private var selection = SelectionViewModel(store: .shared, lockedUntil: Self.lockedUntil)
    @StateObject private var webDomains = WebDomainsViewModel(store: .shared, lockedUntil: Self.lockedUntil)
    @StateObject private var blockNow = BlockNowViewModel(
        shields: ScheduledBlockHandler(store: .shared, blocker: BlockManager()),
        scheduler: SystemActivityScheduler(),
        store: .shared
    )
    @StateObject private var schedule = ScheduleViewModel(
        scheduler: SystemActivityScheduler(),
        shields: ScheduledBlockHandler(store: .shared, blocker: BlockManager()),
        store: .shared
    )

    /// Built once: `lockedUntil()` runs on every render and minute tick, and a new handler per
    /// call allocated a BlockManager + ManagedSettingsStore each time (#22).
    private static let lockQuery = ScheduledBlockHandler(store: .shared, blocker: BlockManager())

    /// Block now lock or schedule window: while either runs, nothing may be removed.
    private static func lockedUntil() -> Date? {
        lockQuery.lockedUntil(now: Date(), calendar: .autoupdatingCurrent)
    }

    init() {
        Log.app.info("launch")
    }

    var body: some Scene {
        WindowGroup {
            RootView(auth: auth, selection: selection, webDomains: webDomains, blockNow: blockNow, schedule: schedule,
                     usageReports: UsageReportHost.Page.allCases.map {
                         UsageReportItem(title: $0.title, report: AnyView(UsageReportHost(page: $0)))
                     })
        }
    }
}
