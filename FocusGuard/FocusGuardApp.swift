import SwiftUI

@main
struct FocusGuardApp: App {
    init() {
        Log.app.info("launch")
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
