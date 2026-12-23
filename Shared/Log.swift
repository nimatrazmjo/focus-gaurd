import os

/// Structured logging (harness rule 10). Filter in Console.app by subsystem.
enum Log {
    private static let subsystem = "com.nimat.focusguard"
    static let app = Logger(subsystem: subsystem, category: "app")
    static let store = Logger(subsystem: subsystem, category: "store")
    static let block = Logger(subsystem: subsystem, category: "block")
    static let monitor = Logger(subsystem: subsystem, category: "monitor")
    static let shield = Logger(subsystem: subsystem, category: "shield")
    /// Usage report: counts only — never durations or app names.
    static let usage = Logger(subsystem: subsystem, category: "usage")
}
