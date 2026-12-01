import DeviceActivity
import FamilyControls
import XCTest

final class ScheduledBlockHandlerTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!
    private var blocker: FakeBlocker!
    private var handler: ScheduledBlockHandler!

    override func setUp() {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
        blocker = FakeBlocker()
        handler = ScheduledBlockHandler(store: store, blocker: blocker)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testStartAppliesStoredSelectionAndWebList() throws {
        let selection = try SelectionFixtures.selection(apps: 2, categories: 1)
        store.write(selection, for: .selection)
        store.write(["fb.com"], for: .webDomains)
        handler.intervalDidStart(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: selection, webDomains: ["fb.com"]))])
    }

    func testStartWithNothingStoredUsesDefaultWebList() {
        handler.intervalDidStart(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults))])
    }

    func testStartWithNothingAtAllSkips() {
        store.write([String](), for: .webDomains)
        handler.intervalDidStart(.dailyFocus)
        XCTAssertTrue(blocker.calls.isEmpty)
    }

    func testStartWithCorruptSelectionStillBlocksWeb() {
        defaults.set(Data("junk".utf8), forKey: AppGroupStore.Key.selection.rawValue)
        handler.intervalDidStart(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults))])
    }

    func testEndClears() {
        handler.intervalDidEnd(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testEndKeepsShieldsWhileManualBlockActive() {
        store.write(true, for: .manualBlockActive)
        handler.intervalDidEnd(.dailyFocus)
        XCTAssertTrue(blocker.calls.isEmpty)
    }

    func testEndClearsWhenManualBlockWasTurnedOff() {
        store.write(false, for: .manualBlockActive)
        handler.intervalDidEnd(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testOtherActivitiesIgnored() {
        let other = DeviceActivityName("other")
        handler.intervalDidStart(other)
        handler.intervalDidEnd(other)
        XCTAssertTrue(blocker.calls.isEmpty)
    }
}
