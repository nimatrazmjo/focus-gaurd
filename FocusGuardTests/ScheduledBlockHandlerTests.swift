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

    /// #18: a plain schedule window must not close the escape hatches.
    func testScheduleWindowAppliesUnlocked() throws {
        store.write(try SelectionFixtures.selection(apps: 1), for: .selection)
        handler.intervalDidStart(.dailyFocus)
        XCTAssertEqual(blocker.lockedFlags, [false])
    }

    func testLegacyBlockNowWithoutEndAppliesUnlocked() throws {
        store.write(try SelectionFixtures.selection(apps: 1), for: .selection)
        store.write(true, for: .manualBlockActive)
        handler.reconcile(now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.lockedFlags, [false])
    }

    func testRunningLockAppliesLocked() throws {
        try lockedBlock(until: ScheduleTests.at(13, 0))
        handler.reconcile(now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.lockedFlags, [true])
    }

    func testEndedLockInsideWindowAppliesUnlocked() throws {
        try lockedBlock(until: ScheduleTests.at(12, 0))
        store.write(Schedule(startMinutes: 11 * 60, endMinutes: 14 * 60, isEnabled: true), for: .schedule)
        handler.intervalDidStart(.lockEnd, now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.lockedFlags, [false], "lock over: app can be deleted again")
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

    // MARK: - F012 lock

    private func lockedBlock(until end: Date) throws {
        store.write(try SelectionFixtures.selection(apps: 1), for: .selection)
        store.write(true, for: .manualBlockActive)
        store.write(end, for: .manualBlockUntil)
    }

    func testRunningLockKeepsBlockNowOn() throws {
        let end = ScheduleTests.at(13, 0)
        try lockedBlock(until: end)
        handler.reconcile(now: ScheduleTests.at(12, 59), calendar: ScheduleTests.utc)
        if case .apply = blocker.calls.last {} else { XCTFail("must apply") }
        XCTAssertEqual(handler.manualLockEnd(now: ScheduleTests.at(12, 59)), end)
    }

    func testLockEndBoundaryTurnsBlockNowOffAndClears() throws {
        try lockedBlock(until: ScheduleTests.at(13, 0))
        handler.intervalDidStart(.lockEnd, now: ScheduleTests.at(13, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.calls, [.clear])
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
        XCTAssertNil(store.read(Date.self, for: .manualBlockUntil))
    }

    func testLockEndBoundaryBeforeEndKeepsBlock() throws {
        try lockedBlock(until: ScheduleTests.at(13, 0).addingTimeInterval(86_400))
        handler.intervalDidStart(.lockEnd, now: ScheduleTests.at(13, 0), calendar: ScheduleTests.utc)
        if case .apply = blocker.calls.last {} else { XCTFail("daily check before the end day keeps the block") }
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), true)
    }

    func testExactLockEndBoundaryTurnsBlockNowOff() throws {
        try lockedBlock(until: ScheduleTests.at(13, 0))
        handler.intervalDidStart(.lockEndExact, now: ScheduleTests.at(13, 0), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.calls, [.clear])
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testLockEndIntervalEndAlsoChecks() throws {
        try lockedBlock(until: ScheduleTests.at(13, 0))
        handler.intervalDidEnd(.lockEnd, now: ScheduleTests.at(13, 15), calendar: ScheduleTests.utc)
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testEndedLockInsideWindowKeepsScheduleShields() throws {
        try lockedBlock(until: ScheduleTests.at(12, 0))
        store.write(Schedule(startMinutes: 11 * 60, endMinutes: 14 * 60, isEnabled: true), for: .schedule)
        handler.intervalDidStart(.lockEnd, now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc)
        if case .apply = blocker.calls.last {} else { XCTFail("window still blocks") }
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testLockedUntilIsTheLaterOfLockAndWindow() throws {
        store.write(Schedule(startMinutes: 11 * 60, endMinutes: 14 * 60, isEnabled: true), for: .schedule)
        let noon = ScheduleTests.at(12, 0)
        XCTAssertEqual(handler.lockedUntil(now: noon, calendar: ScheduleTests.utc), ScheduleTests.at(14, 0))
        try lockedBlock(until: ScheduleTests.at(13, 0))
        XCTAssertEqual(handler.lockedUntil(now: noon, calendar: ScheduleTests.utc), ScheduleTests.at(14, 0))
        store.write(ScheduleTests.at(18, 0), for: .manualBlockUntil)
        XCTAssertEqual(handler.lockedUntil(now: noon, calendar: ScheduleTests.utc), ScheduleTests.at(18, 0))
        XCTAssertNil(handler.lockedUntil(now: ScheduleTests.at(19, 0), calendar: ScheduleTests.utc))
    }

    func testLegacyBlockNowIsNotLocked() {
        store.write(true, for: .manualBlockActive)
        XCTAssertNil(handler.lockedUntil(now: ScheduleTests.at(12, 0), calendar: ScheduleTests.utc))
    }
}
