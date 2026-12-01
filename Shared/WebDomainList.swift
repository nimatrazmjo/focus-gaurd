import Foundation

/// Web domains blocked via `WebContentSettings` filter. Shared so the app, BlockManager and the
/// monitor extension all read the same list.
enum WebDomainList {
    static let defaults = ["facebook.com", "instagram.com", "m.facebook.com", "fb.com", "l.instagram.com"]

    /// Cap to keep the filter list small; the documented ManagedSettings web limit is ~50 entries.
    static let maxCount = 50

    enum ValidationError: Error, Equatable {
        case empty
        case invalid
        case duplicate
        case limitReached
    }

    /// Stored list, or the defaults when the user has never edited it. An edited empty list stays
    /// empty. Re-applies the invariant (normalized, deduped, ≤ maxCount) so a tampered or
    /// older-format store can't break the UI or the filter.
    static func load(from store: AppGroupStore) -> [String] {
        guard let stored = store.read([String].self, for: .webDomains) else { return defaults }
        var seen = Set<String>()
        let clean = stored.compactMap { try? normalize($0).get() }.filter { seen.insert($0).inserted }
        return Array(clean.prefix(maxCount))
    }

    static func save(_ domains: [String], to store: AppGroupStore) {
        store.write(domains, for: .webDomains)
    }

    /// Turns user input ("https://www.Facebook.com/home?x=1") into a bare host ("www.facebook.com").
    static func normalize(_ input: String) -> Result<String, ValidationError> {
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !text.isEmpty else { return .failure(.empty) }
        if let scheme = text.range(of: "://") { text = String(text[scheme.upperBound...]) }
        if let cut = text.firstIndex(where: { "/?#".contains($0) }) { text = String(text[..<cut]) }
        if let at = text.lastIndex(of: "@") { text = String(text[text.index(after: at)...]) }
        if let colon = text.firstIndex(of: ":") { text = String(text[..<colon]) }
        while text.hasSuffix(".") { text.removeLast() }
        return isValidHost(text) ? .success(text) : .failure(.invalid)
    }

    /// Validates and appends; returns the new list or why it was rejected.
    static func adding(_ input: String, to domains: [String]) -> Result<[String], ValidationError> {
        switch normalize(input) {
        case .failure(let error):
            return .failure(error)
        case .success(let host):
            guard !domains.contains(host) else { return .failure(.duplicate) }
            guard domains.count < maxCount else { return .failure(.limitReached) }
            return .success(domains + [host])
        }
    }

    private static func isValidHost(_ host: String) -> Bool {
        guard host.count <= 253 else { return false }
        let labels = host.split(separator: ".", omittingEmptySubsequences: false)
        guard labels.count >= 2, let tld = labels.last, tld.count >= 2,
              tld.allSatisfy({ $0.isASCII && $0.isLetter }) else { return false }
        return labels.allSatisfy { label in
            (1...63).contains(label.count)
                && label.first != "-" && label.last != "-"
                && label.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }
        }
    }
}
