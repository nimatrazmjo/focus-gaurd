import ManagedSettings

/// How FocusGuard responds to shield buttons. MVP: the only button is "Close" (primary), which
/// dismisses the shielded app/site. There is no unlock, so anything else keeps the shield up.
enum ShieldActionPolicy {
    static func response(for action: ShieldAction) -> ShieldActionResponse {
        switch action {
        case .primaryButtonPressed:
            return .close
        case .secondaryButtonPressed,
             .firstSecondarySubmenuItemPressed,      // iOS 26.4+ submenu items (never configured)
             .secondSecondarySubmenuItemPressed,
             .thirdSecondarySubmenuItemPressed:
            return .none
        @unknown default:
            return .none
        }
    }
}
