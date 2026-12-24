import Foundation

/// The reports on Home, in order. In Shared so tests can check the content fits the heights.
enum UsageReportPage: CaseIterable {
    case week, today, apps

    var title: String {
        switch self {
        case .week: return "Screen time this week"
        case .today: return "Screen time today"
        case .apps: return "Top apps this week"
        }
    }

    /// Row height at `textScale` (1 = default text size). Fixed because the remote view has no
    /// intrinsic size and can't scroll. Accessibility sizes stack and wrap text, so need more.
    func height(textScale: CGFloat, isAccessibilitySize: Bool) -> CGFloat {
        let base: CGFloat
        switch self {
        case .week: base = isAccessibilitySize ? 520 : 470
        case .today: base = 400
        case .apps: base = isAccessibilitySize ? 700 : 420
        }
        return base * max(textScale, 1)
    }
}
