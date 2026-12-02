import Foundation

/// Editable list of blocked web domains (defaults + user additions), persisted to the App Group.
@MainActor
final class WebDomainsViewModel: ObservableObject {
    @Published private(set) var domains: [String]
    @Published var draft = ""
    @Published private(set) var errorMessage: String?

    private let store: AppGroupStore

    init(store: AppGroupStore) {
        self.store = store
        self.domains = WebDomainList.load(from: store)
    }

    var canAdd: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var isDefaultList: Bool { domains == WebDomainList.defaults }

    func add() {
        guard canAdd else { return }   // Return on an empty field: no error, like the disabled button
        switch WebDomainList.adding(draft, to: domains) {
        case .success(let updated):
            commit(updated)
            draft = ""
            errorMessage = nil
        case .failure(let error):
            errorMessage = Self.message(for: error)
        }
    }

    func remove(atOffsets offsets: IndexSet) {
        commit(domains.enumerated().filter { !offsets.contains($0.offset) }.map(\.element))
    }

    func resetToDefaults() {
        commit(WebDomainList.defaults)
        errorMessage = nil
    }

    private func commit(_ updated: [String]) {
        domains = updated
        WebDomainList.save(updated, to: store)
        Log.app.info("web domains saved count=\(updated.count)")
    }

    static func message(for error: WebDomainList.ValidationError) -> String {
        switch error {
        case .empty: return "Enter a website, like facebook.com."
        case .invalid: return "That doesn't look like a website address."
        case .duplicate: return "That website is already in the list."
        case .limitReached: return "You can block up to \(WebDomainList.maxCount) websites."
        }
    }
}
