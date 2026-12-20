import DeviceActivity
import SwiftUI

extension DeviceActivityReport.Context {
    static let weekComparison = Self(UsageReportContextID.weekComparison)
}

/// Hosts the sandboxed usage report (layer rule 4: only `FocusGuard/Reports` builds
/// DeviceActivityReport; Views get it injected). The filter is day-stable, so the report is
/// recreated explicitly on foreground and at midnight to pick up fresh numbers.
struct UsageReportHost: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date()
    @State private var refreshKey = 0
    @State private var wasBackgrounded = false

    var body: some View {
        DeviceActivityReport(.weekComparison, filter: UsageWindow.filter(now: now, calendar: .autoupdatingCurrent))
            .id(refreshKey)
            .onChange(of: scenePhase) { phase in
                // Only after a real background: Control Center / alerts (inactive → active) don't reload.
                if phase == .background { wasBackgrounded = true }
                if phase == .active && wasBackgrounded {
                    wasBackgrounded = false
                    refresh("foreground")
                }
            }
            .task {
                for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged) {
                    refresh("day changed")
                }
            }
    }

    private func refresh(_ reason: String) {
        now = Date()
        refreshKey += 1
        Log.usage.info("report refresh: \(reason, privacy: .public)")
    }
}
