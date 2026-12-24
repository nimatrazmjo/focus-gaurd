import DeviceActivity
import ExtensionKit
import SwiftUI

extension DeviceActivityReport.Context {
    static let weekComparison = Self(UsageReportContextID.weekComparison)
    static let todayHourly = Self(UsageReportContextID.todayHourly)
}

/// Draws FocusGuard's usage report in a sandboxed process: the app only shows these pixels and
/// never sees the numbers. No App Group, no network, no files (layer rule 7).
@main
struct UsageReport: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        WeekComparisonReport { WeekComparisonView(comparison: $0) }
        TodayHourlyReport { TodayHourlyView(hours: $0) }
    }
}

/// Daily segments for last week + this week → `UsageComparison` (all logic lives in Shared).
struct WeekComparisonReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .weekComparison
    let content: (UsageComparison) -> WeekComparisonView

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
    let content: (UsageHours) -> TodayHourlyView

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
