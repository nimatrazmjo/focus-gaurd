import DeviceActivity

/// Seam over `DeviceActivityCenter` so schedule saving is testable in the simulator.
protocol ActivityScheduling {
    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws
    func stopMonitoring(_ activities: [DeviceActivityName])
}

struct SystemActivityScheduler: ActivityScheduling {
    private let center = DeviceActivityCenter()

    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws {
        try center.startMonitoring(activity, during: schedule)
    }

    func stopMonitoring(_ activities: [DeviceActivityName]) {
        center.stopMonitoring(activities)
    }
}
