import Foundation

/// Text + icon shown on FocusGuard's block screen. Pure (no UIKit) so it's unit-tested;
/// ShieldConfigurationExtension turns it into a `ShieldConfiguration`.
struct ShieldContent: Equatable {
    let title: String
    let subtitle: String
    let primaryButton: String
    let iconSystemName: String

    enum Target: Equatable {
        case app(name: String?)
        case website(domain: String?)
    }

    static let subtitleText = "FocusGuard is blocking this right now. Close it and get back to what matters."
    static let closeButton = "Close"
    static let icon = "shield.lefthalf.filled"

    static func make(for target: Target) -> ShieldContent {
        ShieldContent(title: title(for: target), subtitle: subtitleText,
                      primaryButton: closeButton, iconSystemName: icon)
    }

    private static func title(for target: Target) -> String {
        switch target {
        case .app(let name):
            guard let name = clean(name) else { return "This app is blocked" }
            return "\(name) is blocked"
        case .website(let domain):
            guard let domain = clean(domain) else { return "This website is blocked" }
            return "\(domain) is blocked"
        }
    }

    /// Names come from the system; guard against empty/whitespace and absurdly long values.
    private static func clean(_ text: String?) -> String? {
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed.count > 40 ? String(trimmed.prefix(39)) + "…" : trimmed
    }
}
