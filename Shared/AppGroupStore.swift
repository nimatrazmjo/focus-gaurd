import Foundation

/// Thin Codable read/write over the App Group UserDefaults. The only allowed singleton.
final class AppGroupStore {
    static let groupID = "group.com.nimat.focusguard"
    static let shared = AppGroupStore()

    enum Key: String {
        case selection
        case webDomains
        case schedule
        case manualBlockActive
        /// End of the Block now lock (Date); absent = Block now started before locks existed.
        case manualBlockUntil
        case hadAuthorization
    }

    private let defaults: UserDefaults

    /// `UserDefaults(suiteName:)` succeeds even without the App Group entitlement (each process
    /// then gets a private store), so check the container to surface a misconfigured build.
    init(defaults: UserDefaults? = nil) {
        if let defaults {
            self.defaults = defaults
            return
        }
        if FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.groupID) == nil {
            Log.store.fault("App Group \(Self.groupID, privacy: .public) not entitled; state will not be shared")
        }
        self.defaults = UserDefaults(suiteName: Self.groupID) ?? .standard
    }

    func read<T: Decodable>(_ type: T.Type, for key: Key) -> T? {
        guard let data = defaults.data(forKey: key.rawValue) else { return nil }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            Log.store.error("decode failed key=\(key.rawValue, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    func write<T: Encodable>(_ value: T, for key: Key) {
        do {
            defaults.set(try JSONEncoder().encode(value), forKey: key.rawValue)
        } catch {
            Log.store.error("encode failed key=\(key.rawValue, privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
    }

    func remove(_ key: Key) {
        defaults.removeObject(forKey: key.rawValue)
    }
}
