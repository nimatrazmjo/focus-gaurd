import SwiftUI

/// Routes by authorization state. Re-checks on foreground so a revoke in Settings is caught.
struct RootView: View {
    @StateObject private var auth = AuthorizationViewModel(
        client: SystemAuthorizationClient(),
        store: .shared
    )
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch auth.state {
            case .approved:
                HomeView()
            case .notDetermined:
                OnboardingView(
                    isRevoked: auth.isRevoked,
                    isRequesting: auth.isRequesting,
                    errorMessage: auth.errorMessage,
                    onContinue: { Task { await auth.requestAuthorization() } }
                )
            case .denied:
                AccessDeniedView(
                    isRevoked: auth.isRevoked,
                    isRequesting: auth.isRequesting,
                    errorMessage: auth.errorMessage,
                    onRetry: { Task { await auth.requestAuthorization() } }
                )
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active { auth.refresh() }
        }
    }
}
