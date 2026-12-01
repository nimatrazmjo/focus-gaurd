import ManagedSettings

/// Handles shield button taps for apps, categories and websites via ShieldActionPolicy.
final class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(action, target: "app", completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(action, target: "category", completionHandler)
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken,
                         completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(action, target: "web", completionHandler)
    }

    private func respond(_ action: ShieldAction, target: String,
                         _ completionHandler: @escaping (ShieldActionResponse) -> Void) {
        let response = ShieldActionPolicy.response(for: action)
        Log.shield.info("action=\(action.rawValue) target=\(target, privacy: .public) response=\(response.rawValue)")
        completionHandler(response)
    }
}
