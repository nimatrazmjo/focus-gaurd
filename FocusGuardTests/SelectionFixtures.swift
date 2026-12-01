import FamilyControls
import Foundation

/// Builds non-empty `FamilyActivitySelection`s for tests. Tokens are opaque, but their Codable
/// form is `{"data":"<base64, 32 bytes>"}`, so distinct seeds give distinct tokens.
enum SelectionFixtures {
    static func selection(apps: Int = 0, categories: Int = 0, webDomains: Int = 0) throws -> FamilyActivitySelection {
        var seed: UInt8 = 0
        func tokens(_ n: Int) -> String {
            (0..<n).map { _ -> String in
                seed &+= 1
                return #"{"data":"\#(Data(repeating: seed, count: 32).base64EncodedString())"}"#
            }.joined(separator: ",")
        }
        let json = """
        {"applicationTokens":[\(tokens(apps))],"categoryTokens":[\(tokens(categories))],\
        "webDomainTokens":[\(tokens(webDomains))],"includeEntireCategory":false,\
        "untokenizedApplicationIdentifiers":[],"untokenizedCategoryIdentifiers":[],\
        "untokenizedWebDomainIdentifiers":[]}
        """
        return try JSONDecoder().decode(FamilyActivitySelection.self, from: Data(json.utf8))
    }
}
