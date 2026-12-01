import SwiftUI

@main
struct FocusGuardApp: App {
    /// Composition root: the only place system clients and the shared store are wired up.
    @StateObject private var auth = AuthorizationViewModel(
        client: SystemAuthorizationClient(),
        store: .shared
    )
    @StateObject private var selection = SelectionViewModel(store: .shared)
    @StateObject private var webDomains = WebDomainsViewModel(store: .shared)
    @StateObject private var blockNow = BlockNowViewModel(
        shields: ScheduledBlockHandler(store: .shared, blocker: BlockManager()),
        store: .shared
    )
    @StateObject private var schedule = ScheduleViewModel(
        scheduler: SystemActivityScheduler(),
        shields: ScheduledBlockHandler(store: .shared, blocker: BlockManager()),
        store: .shared
    )

    init() {
        Log.app.info("launch")
    }

    var body: some Scene {
        WindowGroup {
            RootView(auth: auth, selection: selection, webDomains: webDomains, blockNow: blockNow, schedule: schedule)
        }
    }
}
