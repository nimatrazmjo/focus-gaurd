import DeviceActivity
import ManagedSettings

extension ManagedSettingsStore.Name {
    static let focus = Self("focus")
}

extension DeviceActivityName {
    static let dailyFocus = Self("dailyFocus")
    /// Daily check that turns Block now off once its lock has ended (BlockLock).
    static let lockEnd = Self("lockEnd")
}
