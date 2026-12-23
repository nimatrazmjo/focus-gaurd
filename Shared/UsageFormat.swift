import Foundation

/// Text for usage numbers: "3h 12m", "45m", "<1m", "0m"; deltas "↑12%", "↓8%", "—".
enum UsageFormat {
    static func duration(_ seconds: TimeInterval) -> String {
        guard seconds > 0, seconds.isFinite else { return "0m" }
        let minutes = Int(seconds / 60)
        guard minutes > 0 else { return "<1m" }
        let (h, m) = (minutes / 60, minutes % 60)
        if h == 0 { return "\(m)m" }
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }

    /// Rounds to 0% (shown neutral, neither up nor down).
    static func isFlat(_ fraction: Double) -> Bool { fraction.isFinite && Int((abs(fraction) * 100).rounded()) == 0 }

    /// VoiceOver: "down 28 percent", "up 12 percent", "no change".
    static func spokenDelta(_ fraction: Double) -> String {
        guard fraction.isFinite, !isFlat(fraction) else { return "no change" }
        return (fraction > 0 ? "up " : "down ") + "\(Int((abs(fraction) * 100).rounded())) percent"
    }

    static func delta(_ fraction: Double?) -> String {
        guard let fraction, fraction.isFinite else { return "—" }
        if isFlat(fraction) { return "0%" }
        return (fraction > 0 ? "↑" : "↓") + "\(Int((abs(fraction) * 100).rounded()))%"
    }
}
