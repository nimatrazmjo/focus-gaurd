import Foundation

/// Daily block window. DeviceActivity conversion arrives in Phase 04 (F006).
struct Schedule: Codable, Equatable {
    var start: DateComponents
    var end: DateComponents
    var isEnabled: Bool
}
