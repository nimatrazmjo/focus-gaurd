/// Report context ids: a cross-process contract between the app (DeviceActivityReport) and
/// UsageReportExtension (DeviceActivityReportScene). Changing one breaks the report silently.
/// `DeviceActivityReport.Context` is a SwiftUI-overlay type, so each side wraps these raw ids.
enum UsageReportContextID {
    static let weekComparison = "weekComparison"
    static let todayHourly = "todayHourly"
    static let topApps = "topApps"

    static let all = [weekComparison, todayHourly, topApps]
}
