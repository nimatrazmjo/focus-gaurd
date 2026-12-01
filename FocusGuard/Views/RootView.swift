import SwiftUI

/// Routes by authorization state. Re-checks on foreground so a revoke in Settings is caught.
struct RootView: View {
    @ObservedObject var auth: AuthorizationViewModel
    @ObservedObject var selection: SelectionViewModel
    @ObservedObject var webDomains: WebDomainsViewModel
    @ObservedObject var blockNow: BlockNowViewModel
    @ObservedObject var schedule: ScheduleViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var wasBackgrounded = false

    var body: some View {
        Group {
            switch auth.state {
            case .checking:
                ProgressView()
            case .approved:
                HomeView(selection: selection, webDomains: webDomains, blockNow: blockNow, schedule: schedule)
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
        // Runs on appear and on every change, so a revoke found at launch is handled too.
        .task(id: auth.state) { authorizationChanged(auth.state) }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .background:
                wasBackgrounded = true
            case .active:
                auth.refresh(returningFromBackground: wasBackgrounded)
                wasBackgrounded = false
            default:
                break
            }
        }
    }

    private func authorizationChanged(_ state: AuthorizationViewModel.State) {
        if state == .approved {
            schedule.resume()
        } else if auth.isRevoked {
            blockNow.accessLost()
        }
    }
}
