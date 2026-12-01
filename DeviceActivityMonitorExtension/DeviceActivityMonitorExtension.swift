import DeviceActivity

/// Applies/clears shields on schedule boundaries. Logic arrives in Phase 04 (F006).
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        Log.monitor.info("intervalDidStart \(activity.rawValue, privacy: .public)")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        Log.monitor.info("intervalDidEnd \(activity.rawValue, privacy: .public)")
    }
}
