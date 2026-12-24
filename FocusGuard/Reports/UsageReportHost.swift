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
/// Display only: iOS gives the remote view every touch in its area, which would stop Home from
/// scrolling, so a barely visible host layer on top takes the touches instead.
struct UsageReportHost: View {
    enum Page: String, CaseIterable {
        case week, today, apps

        var title: String {
            switch self {
            case .week: return "Screen time this week"
            case .today: return "Screen time today"
            case .apps: return "Most used apps"
            }
        }

        /// The remote view has no intrinsic size. Fits the fullest report at the default text size.
        var height: CGFloat {
            switch self {
            case .week: return 470
            case .today: return 400
            case .apps: return 380
            }
        }
    }

    let page: Page
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1
    @State private var now = Date()
    @State private var refreshKey = 0
    @State private var wasBackgrounded = false
    @State private var isSlow = false

    var body: some View {
        ZStack {
            // Behind the report: its opaque background covers this once it draws.
            VStack(spacing: 12) {
                ProgressView("Loading usage…")
                if isSlow {
                    Text("Taking longer than usual. Check that Screen Time is on in Settings, then come back.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            report
                .id(refreshKey)
            // Not Color.clear: a fully transparent layer may not be hit-tested above a remote view.
            Color(.secondarySystemGroupedBackground)
                .opacity(0.02)
                .contentShape(Rectangle())
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .frame(height: page.height * max(textScale, 1))
        .task(id: refreshKey) {
            isSlow = false
            do { try await Task.sleep(for: .seconds(10)) } catch { return }   // cancelled by a refresh
            isSlow = true
        }
        .onAppear { now = Date() }   // scrolled back into view: a new day changes the filter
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

    private var report: DeviceActivityReport {
        switch page {
        case .week: return DeviceActivityReport(.weekComparison, filter: UsageWindow.filter(now: now, calendar: .autoupdatingCurrent))
        case .today: return DeviceActivityReport(.todayHourly, filter: UsageWindow.todayFilter(now: now, calendar: .autoupdatingCurrent))
        case .apps: return DeviceActivityReport(.topApps, filter: UsageWindow.filter(now: now, calendar: .autoupdatingCurrent))
        }
    }

    private func refresh(_ reason: String) {
        now = Date()
        refreshKey += 1
        Log.usage.info("report refresh: \(reason, privacy: .public)")
    }
}
