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
/// One report at a time, never inside a host ScrollView: the remote view takes every touch in its
/// area, so a host can't scroll over it. Tall reports scroll inside the extension (`ReportPage`).
struct UsageReportHost: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date()
    @State private var refreshKey = 0
    @State private var wasBackgrounded = false

    private enum Page: String, CaseIterable {
        case week = "Week", today = "Today", apps = "Apps"
    }
    @State private var page = Page.week
    @State private var isSlow = false

    /// A new id recreates the report (tab switch, foreground, midnight).
    private var reportID: String { "\(page.rawValue)-\(refreshKey)" }

    var body: some View {
        VStack(spacing: 12) {
            Picker("Report", selection: $page) {
                ForEach(Page.allCases, id: \.self) { Text($0.rawValue) }
            }
            .pickerStyle(.segmented)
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
                    .id(reportID)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .task(id: reportID) {
                isSlow = false
                do { try await Task.sleep(for: .seconds(10)) } catch { return }   // cancelled by a tab switch
                isSlow = true
            }
        }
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
