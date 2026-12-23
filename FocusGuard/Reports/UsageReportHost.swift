import DeviceActivity
import SwiftUI

extension DeviceActivityReport.Context {
    static let weekComparison = Self(UsageReportContextID.weekComparison)
    static let todayHourly = Self(UsageReportContextID.todayHourly)
    static let topApps = Self(UsageReportContextID.topApps)
}

/// Hosts the sandboxed usage reports (layer rule 4: only `FocusGuard/Reports` builds
/// DeviceActivityReport; Views get it injected). The filters are day-stable, so the reports are
/// recreated explicitly on foreground and at midnight to pick up fresh numbers.
struct UsageReportHost: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date()
    @State private var refreshKey = 0
    @State private var wasBackgrounded = false

    var body: some View {
        VStack(spacing: 16) {
            card(DeviceActivityReport(.weekComparison, filter: UsageWindow.filter(now: now, calendar: .autoupdatingCurrent)),
                 height: 500)
            card(DeviceActivityReport(.todayHourly, filter: UsageWindow.todayFilter(now: now, calendar: .autoupdatingCurrent)),
                 height: 260)
            card(DeviceActivityReport(.topApps, filter: UsageWindow.filter(now: now, calendar: .autoupdatingCurrent)),
                 height: 380)
        }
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

    /// Fixed height (the remote view has no intrinsic size); spinner shows until the report draws.
    private func card(_ report: DeviceActivityReport, height: CGFloat) -> some View {
        ZStack {
            ProgressView("Loading usage…")
            report
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func refresh(_ reason: String) {
        now = Date()
        refreshKey += 1
        Log.usage.info("report refresh: \(reason, privacy: .public)")
    }
}
