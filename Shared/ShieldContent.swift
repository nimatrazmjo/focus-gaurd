import Foundation

/// Text + icon shown on FocusGuard's block screen. Pure (no UIKit) so it's unit-tested;
/// ShieldConfigurationExtension turns it into a `ShieldConfiguration`.
struct ShieldContent {
    let title: String
    let subtitle: String
    let primaryButton: String
    let iconSystemName: String

    enum Target {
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
            guard let name = clean(name, keepEnd: false) else { return "This app is blocked" }
            return "\(name) is blocked"
        case .website(let domain):
            guard let domain = clean(domain, keepEnd: true) else { return "This website is blocked" }
            return "\(domain) is blocked"
        }
    }

    static let maxNameLength = 40

    /// Names come from the system; guard against empty/whitespace and absurdly long values.
    /// Apps keep their beginning ("Facebook Mess…"); domains keep their end ("…example.com") so the
    /// registrable site stays visible.
    private static func clean(_ text: String?, keepEnd: Bool) -> String? {
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        guard trimmed.count > maxNameLength else { return trimmed }
        let keep = maxNameLength - 1
        if keepEnd {
            let tail = String(trimmed.suffix(keep)).drop(while: { $0 == "." || $0.isWhitespace })
            return "…" + tail
        }
        let head = String(trimmed.prefix(keep))
        return head.replacingOccurrences(of: "\\s+$", with: "", options: .regularExpression) + "…"
    }
}
