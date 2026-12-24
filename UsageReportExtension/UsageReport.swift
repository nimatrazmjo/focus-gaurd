import DeviceActivity
import ExtensionKit
import FamilyControls
import ManagedSettings
import SwiftUI

extension DeviceActivityReport.Context {
    static let weekComparison = Self(UsageReportContextID.weekComparison)
    static let todayHourly = Self(UsageReportContextID.todayHourly)
    static let topApps = Self(UsageReportContextID.topApps)
}

/// Draws FocusGuard's usage report in a sandboxed process: the app only shows these pixels and
/// never sees the numbers. No App Group, no network, no files (layer rule 7).
@main
struct UsageReport: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        WeekComparisonReport { data in ReportPage { WeekComparisonView(comparison: data) } }
        TodayHourlyReport { data in ReportPage { TodayHourlyView(hours: data) } }
        TopAppsReport { data in ReportPage { TopAppsView(top: data, name: AppName.init) } }
    }
}

/// Scrolls inside the report process: the host never sees touches that start on the report.
struct ReportPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView { content }
            .background(.background)
    }
}

/// Daily segments for last week + this week → `UsageComparison` (all logic lives in Shared).
struct WeekComparisonReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .weekComparison
    let content: (UsageComparison) -> ReportPage<WeekComparisonView>

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> UsageComparison {
        var samples: [UsageSample] = []
        for await item in data {
            for await segment in item.activitySegments {
                samples.append(UsageSample(interval: segment.dateInterval, duration: segment.totalActivityDuration))
            }
        }
        Log.usage.info("week report: \(samples.count, privacy: .public) segments")
        return UsageComparison(samples: samples, now: Date(), calendar: .autoupdatingCurrent)
    }
}

/// Hourly segments for today → `UsageHours`.
struct TodayHourlyReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .todayHourly
    let content: (UsageHours) -> ReportPage<TodayHourlyView>

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> UsageHours {
        var samples: [UsageSample] = []
        for await item in data {
            for await segment in item.activitySegments {
                samples.append(UsageSample(interval: segment.dateInterval, duration: segment.totalActivityDuration))
            }
        }
        Log.usage.info("hourly report: \(samples.count, privacy: .public) segments")
        return UsageHours(samples: samples, now: Date(), calendar: .autoupdatingCurrent)
    }
}

/// Per-app daily usage for both weeks → top 5 this week vs the same days last week.
struct TopAppsReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .topApps
    let content: (TopUsage<Application>) -> ReportPage<TopAppsView<Application, AppName>>

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> TopUsage<Application> {
        var samples: [(key: Application, sample: UsageSample)] = []
        for await item in data {
            for await segment in item.activitySegments {
                for await category in segment.categories {
                    for await app in category.applications {
                        samples.append((app.application, UsageSample(interval: segment.dateInterval,
                                                                     duration: app.totalActivityDuration)))
                    }
                }
            }
        }
        Log.usage.info("top apps report: \(samples.count, privacy: .public) app-days")
        return TopUsage(samples: samples, now: Date(), calendar: .autoupdatingCurrent)
    }
}

/// App name + icon from its token (drawn by the system; FocusGuard never learns which app it is).
struct AppName: View {
    let app: Application

    var body: some View {
        if let token = app.token {
            Label(token)
        } else {
            Text(app.localizedDisplayName ?? "App")
        }
    }
}
