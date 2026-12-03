import DeviceActivity
import ManagedSettings

extension ManagedSettingsStore.Name {
    static let focus = Self("focus")
}

extension DeviceActivityName {
    static let dailyFocus = Self("dailyFocus")
    /// Daily check that turns Block now off once its lock has ended (BlockLock).
    static let lockEnd = Self("lockEnd")
    /// One-off check at the exact lock end, pinned to its time zone (BlockLock.exactEndSchedule).
    static let lockEndExact = Self("lockEndExact")
    /// Both lock-end monitors, registered and stopped together.
    static let lockEndActivities: [Self] = [.lockEnd, .lockEndExact]
}
