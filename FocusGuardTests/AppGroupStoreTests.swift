import FamilyControls
import XCTest

final class AppGroupStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!

    override func setUp() {
        super.setUp()
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testRoundTripsCodableValue() {
        store.write(["facebook.com", "instagram.com"], for: .webDomains)
        XCTAssertEqual(store.read([String].self, for: .webDomains), ["facebook.com", "instagram.com"])
    }

    func testMissingKeyReadsNil() {
        XCTAssertNil(store.read(Bool.self, for: .manualBlockActive))
    }

    func testCorruptDataReadsNilInsteadOfCrashing() {
        defaults.set(Data("not json".utf8), forKey: AppGroupStore.Key.schedule.rawValue)
        XCTAssertNil(store.read(Schedule.self, for: .schedule))
    }

    func testTypeMismatchReadsNil() {
        store.write("text", for: .manualBlockActive)
        XCTAssertNil(store.read(Bool.self, for: .manualBlockActive))
    }

    func testRemoveDeletesValue() {
        store.write(true, for: .manualBlockActive)
        store.remove(.manualBlockActive)
        XCTAssertNil(store.read(Bool.self, for: .manualBlockActive))
    }

    func testOverwriteReplacesValue() {
        store.write(true, for: .manualBlockActive)
        store.write(false, for: .manualBlockActive)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testEmptyFamilyActivitySelectionRoundTrips() {
        store.write(FamilyActivitySelection(), for: .selection)
        let decoded = store.read(FamilyActivitySelection.self, for: .selection)
        XCTAssertNotNil(decoded)
        XCTAssertTrue(decoded?.applicationTokens.isEmpty ?? false)
        XCTAssertTrue(decoded?.categoryTokens.isEmpty ?? false)
    }
}
