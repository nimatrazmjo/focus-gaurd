import DeviceActivity
import FamilyControls
import XCTest

final class ScheduledBlockHandlerTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!
    private var blocker: FakeBlocker!
    private var handler: ScheduledBlockHandler!
    private var authorized = true

    override func setUp() {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
        blocker = FakeBlocker()
        authorized = true
        handler = ScheduledBlockHandler(store: store, blocker: blocker, isAuthorized: { [unowned self] in self.authorized })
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

    func testStartWithNothingAtAllClears() {
        store.write([String](), for: .webDomains)
        handler.intervalDidStart(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.clear])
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
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults))])
    }

    func testEndClearsWhenManualBlockWasTurnedOff() {
        store.write(false, for: .manualBlockActive)
        handler.intervalDidEnd(.dailyFocus)
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testUnauthorizedTouchesNothing() {
        authorized = false
        store.write(true, for: .manualBlockActive)
        handler.intervalDidStart(.dailyFocus)
        handler.intervalDidEnd(.dailyFocus)
        handler.reconcile(scheduleActive: false)
        XCTAssertTrue(blocker.calls.isEmpty)
    }

    func testManualWithNothingSelectedClears() {
        store.write(true, for: .manualBlockActive)
        store.write([String](), for: .webDomains)
        handler.reconcile(scheduleActive: false)
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testExplicitPlanOverridesStoredTargets() throws {
        let plan = BlockPlan(selection: try SelectionFixtures.selection(apps: 3), webDomains: ["x.com"])
        handler.reconcile(scheduleActive: true, plan: plan)
        XCTAssertEqual(blocker.calls, [.apply(plan)])
    }

    func testReconcileNowFollowsSavedSchedule() {
        let window = Schedule(startMinutes: 11 * 60, endMinutes: 13 * 60, isEnabled: true)
        store.write(window, for: .schedule)
        let cal = ScheduleTests.utc
        XCTAssertTrue(handler.isScheduleActive(now: ScheduleTests.at(11, 0), calendar: cal))
        XCTAssertFalse(handler.isScheduleActive(now: ScheduleTests.at(13, 0), calendar: cal))
        handler.reconcile(now: ScheduleTests.at(12, 0), calendar: cal)
        XCTAssertEqual(blocker.calls.last, .apply(BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults)))
        handler.reconcile(now: ScheduleTests.at(14, 0), calendar: cal)
        XCTAssertEqual(blocker.calls.last, .clear)
    }

    func testDisabledScheduleIsNeverActive() {
        store.write(Schedule(startMinutes: 0, endMinutes: 1439, isEnabled: false), for: .schedule)
        XCTAssertFalse(handler.isScheduleActive(now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc))
        handler.reconcile(now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testOtherActivitiesIgnored() {
        let other = DeviceActivityName("other")
        handler.intervalDidStart(other)
        handler.intervalDidEnd(other)
        XCTAssertTrue(blocker.calls.isEmpty)
    }
}
