import SwiftUI

/// Routes by authorization state. Re-checks on foreground so a revoke in Settings is caught.
struct RootView: View {
    @ObservedObject var auth: AuthorizationViewModel
    @ObservedObject var selection: SelectionViewModel
    @ObservedObject var webDomains: WebDomainsViewModel
    @ObservedObject var blockNow: BlockNowViewModel
    @ObservedObject var schedule: ScheduleViewModel
    let usageReports: [UsageReportItem]
    @Environment(\.scenePhase) private var scenePhase
    @State private var wasBackgrounded = false

    var body: some View {
        Group {
            switch auth.state {
            case .checking:
                ProgressView()
            case .approved:
                HomeView(selection: selection, webDomains: webDomains, blockNow: blockNow, schedule: schedule,
                         usageReports: usageReports)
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
        // Runs on appear and on every change: each (re)approval resumes the schedule and re-applies
        // shields a revoke may have dropped. A revoke itself changes nothing (it may be a stale read).
        .task(id: auth.state) {
            if auth.state == .approved {
                schedule.resume()
                blockNow.refresh()
            }
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .background:
                wasBackgrounded = true
            case .active:
                auth.refresh(returningFromBackground: wasBackgrounded)
                if wasBackgrounded && auth.state == .approved { blockNow.refresh() }   // a lock may have ended
                wasBackgrounded = false
            default:
                break
            }
        }
    }
}
