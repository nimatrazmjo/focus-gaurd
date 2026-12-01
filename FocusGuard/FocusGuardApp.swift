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

    init() {
        Log.app.info("launch")
    }

    var body: some Scene {
        WindowGroup {
            RootView(auth: auth, selection: selection, webDomains: webDomains)
        }
    }
}
