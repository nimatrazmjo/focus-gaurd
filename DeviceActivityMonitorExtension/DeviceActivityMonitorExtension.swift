import DeviceActivity
import FamilyControls

/// Applies/clears shields at the daily schedule's boundaries, even when the app isn't running.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let handler = ScheduledBlockHandler(store: .shared, blocker: BlockManager())

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        Log.monitor.info("intervalDidStart \(activity.rawValue, privacy: .public) auth=\(String(describing: AuthorizationCenter.shared.authorizationStatus), privacy: .public)")
        handler.intervalDidStart(activity)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        Log.monitor.info("intervalDidEnd \(activity.rawValue, privacy: .public) auth=\(String(describing: AuthorizationCenter.shared.authorizationStatus), privacy: .public)")
        handler.intervalDidEnd(activity)
    }
}
