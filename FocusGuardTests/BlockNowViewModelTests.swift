import DeviceActivity
import FamilyControls
import XCTest

final class FakeBlocker: Blocking {
    enum Call: Equatable { case apply(BlockPlan), clear }
    private(set) var calls: [Call] = []
    /// `locked` of each apply, in order.
    private(set) var lockedFlags: [Bool] = []
    func apply(_ plan: BlockPlan, locked: Bool) {
        calls.append(.apply(plan))
        lockedFlags.append(locked)
    }
    func clear() { calls.append(.clear) }
}

@MainActor
final class BlockNowViewModelTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!
    private var blocker: FakeBlocker!
    private var scheduler: FakeScheduler!

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
        blocker = FakeBlocker()
        scheduler = FakeScheduler()
        clock = ScheduleTests.at(12, 0)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private var clock = ScheduleTests.at(12, 0)

    private func makeVM() -> BlockNowViewModel {
        BlockNowViewModel(shields: ScheduledBlockHandler(store: store, blocker: blocker),
                          scheduler: scheduler, store: store, calendar: { ScheduleTests.utc }, now: { [unowned self] in self.clock })
    }

    /// Saves an enabled 11:00–13:00 window; the clock (12:00) is inside it.
    private func insideWindow() {
        store.write(Schedule(startMinutes: 11 * 60, endMinutes: 13 * 60, isEnabled: true), for: .schedule)
    }

    func testStartsOffOnFreshInstall() {
        XCTAssertFalse(makeVM().isBlocking)
        XCTAssertTrue(blocker.calls.isEmpty, "launch must not touch the system store")
    }

    func testTurningOnAppliesPlanAndPersists() throws {
        let vm = makeVM()
        let selection = try SelectionFixtures.selection(apps: 2)
        vm.start(days: 1, selection: selection, webDomains: WebDomainList.defaults)
        XCTAssertTrue(vm.isBlocking)
        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: selection, webDomains: WebDomainList.defaults))])
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), true)
    }

    func testTurningOffClearsAndPersists() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        clock = clock.addingTimeInterval(86_400)   // lock ended
        vm.stop(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(blocker.calls.last, .clear)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testNothingToBlockRefusesAndStaysOff() {
        let vm = makeVM()
        vm.start(days: 1, selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(vm.errorMessage, BlockNowViewModel.nothingToBlockMessage)
        XCTAssertTrue(blocker.calls.isEmpty)
        XCTAssertNil(store.read(Bool.self, for: .manualBlockActive))
    }

    func testWebOnlyBlockIsAllowed() {
        let vm = makeVM()
        vm.start(days: 1, selection: FamilyActivitySelection(), webDomains: ["facebook.com"])
        XCTAssertTrue(vm.isBlocking)
    }

    func testErrorClearedOnNextToggle() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: FamilyActivitySelection(), webDomains: [])
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertNil(vm.errorMessage)
    }

    func testStateSurvivesRelaunchWithoutReapplying() throws {
        makeVM().start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        let callsBefore = blocker.calls.count
        let relaunched = makeVM()
        XCTAssertTrue(relaunched.isBlocking)
        XCTAssertEqual(blocker.calls.count, callsBefore, "system store keeps shields; no re-apply on launch")
    }

    func testEditWhileBlockingReappliesNewPlan() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        let edited = try SelectionFixtures.selection(apps: 2)
        vm.targetsChanged(selection: edited, webDomains: ["fb.com"])
        XCTAssertEqual(blocker.calls.last, .apply(BlockPlan(selection: edited, webDomains: ["fb.com"])))
        XCTAssertTrue(vm.isBlocking)
    }

    func testEditingTargetsClearsRefusalMessage() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertNotNil(vm.errorMessage)
        vm.targetsChanged(selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isBlocking, "editing never turns blocking on by itself")
    }

    func testEditWhileNotBlockingDoesNothing() throws {
        let vm = makeVM()
        vm.targetsChanged(selection: try SelectionFixtures.selection(apps: 2), webDomains: ["fb.com"])
        XCTAssertTrue(blocker.calls.isEmpty)
    }

    func testEditThatEmptiesTargetsTurnsUnlockedBlockOff() throws {
        store.write(true, for: .manualBlockActive)   // Block now from before locks existed
        let vm = makeVM()
        vm.targetsChanged(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(blocker.calls.last, .clear)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testTurningOffInsideWindowKeepsScheduleShields() throws {
        insideWindow()
        let selection = try SelectionFixtures.selection(apps: 2)
        let vm = makeVM()
        vm.start(days: 1, selection: selection, webDomains: [])
        clock = clock.addingTimeInterval(86_400)   // lock ended, same time of day: still in window
        vm.stop(selection: selection, webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(blocker.calls.last, .apply(BlockPlan(selection: selection, webDomains: [])))
        XCTAssertFalse(blocker.calls.contains(.clear))
    }

    func testPickingAppsMidWindowAppliesThemWithoutTurningOnBlockNow() throws {
        insideWindow()
        let vm = makeVM()
        let picked = try SelectionFixtures.selection(apps: 2)
        vm.targetsChanged(selection: picked, webDomains: [])
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: picked, webDomains: []))])
        XCTAssertFalse(vm.isBlocking)
    }

    func testEmptyingTargetsMidWindowClears() {
        insideWindow()
        let vm = makeVM()
        vm.targetsChanged(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testEditOutsideWindowWhileOffDoesNothing() throws {
        insideWindow()
        clock = ScheduleTests.at(14, 0)
        makeVM().targetsChanged(selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertTrue(blocker.calls.isEmpty)
    }

    func testEmptyingTargetsWhileOffOutsideWindowDoesNothing() {
        insideWindow()
        clock = ScheduleTests.at(14, 0)
        let vm = makeVM()
        vm.targetsChanged(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertTrue(blocker.calls.isEmpty)
        XCTAssertNil(store.read(Bool.self, for: .manualBlockActive), "no spurious OFF write")
    }

    // MARK: - F012 commitment lock

    func testStartLocksAndRegistersLockEnd() throws {
        let vm = makeVM()
        vm.start(days: 3, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        let end = ScheduleTests.at(12, 0).addingTimeInterval(3 * 86_400)
        XCTAssertEqual(vm.lockedUntil, end)
        XCTAssertEqual(store.read(Date.self, for: .manualBlockUntil), end)
        XCTAssertEqual(scheduler.calls, [.stop(DeviceActivityName.lockEndActivities),
                                         .start(.lockEnd, BlockLock.endSchedule(for: end, calendar: ScheduleTests.utc)),
                                         .start(.lockEndExact, BlockLock.exactEndSchedule(for: end, calendar: ScheduleTests.utc))])
    }

    /// #20: the sheet's preview (rendered at each minute tick) equals the end saved on tap
    /// later in that minute; a tap in a later minute matches that minute's re-rendered preview.
    func testPreviewAtMinuteTickMatchesStoredEnd() throws {
        let tick = ScheduleTests.at(9, 3)
        let preview = BlockLock.end(days: 7, from: tick, calendar: ScheduleTests.utc)
        clock = tick.addingTimeInterval(59)
        let vm = makeVM()
        vm.start(days: 7, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertEqual(vm.lockedUntil, preview)
        XCTAssertEqual(store.read(Date.self, for: .manualBlockUntil), preview)
    }

    func testStopRefusedWhileLocked() throws {
        let vm = makeVM()
        let selection = try SelectionFixtures.selection(apps: 1)
        vm.start(days: 1, selection: selection, webDomains: [])
        let calls = blocker.calls
        clock = clock.addingTimeInterval(86_400 - 60)   // one minute before the end
        vm.stop(selection: selection, webDomains: [])
        XCTAssertTrue(vm.isBlocking)
        XCTAssertEqual(vm.errorMessage?.hasPrefix("Locked until"), true)
        XCTAssertEqual(blocker.calls, calls, "shields untouched")
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), true)
    }

    func testStopAfterLockEndTurnsOffAndStopsMonitor() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        clock = clock.addingTimeInterval(86_400)
        vm.stop(selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertNil(vm.lockedUntil)
        XCTAssertNil(store.read(Date.self, for: .manualBlockUntil))
        XCTAssertEqual(scheduler.calls.last, .stop(DeviceActivityName.lockEndActivities))
    }

    func testLegacyBlockWithoutEndCanBeTurnedOff() {
        store.write(true, for: .manualBlockActive)
        let vm = makeVM()
        XCTAssertNil(vm.lockedUntil)
        vm.stop(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
    }

    func testOutOfRangeDurationRefused() throws {
        let vm = makeVM()
        for days in [0, 366] {
            vm.start(days: days, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
            XCTAssertFalse(vm.isBlocking)
            XCTAssertEqual(vm.errorMessage, BlockNowViewModel.invalidDurationMessage)
        }
        XCTAssertTrue(blocker.calls.isEmpty)
        XCTAssertTrue(scheduler.calls.isEmpty)
    }

    func testMonitorFailureKeepsBlockAndWarns() throws {
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.excessiveActivities
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertTrue(vm.isBlocking)
        XCTAssertEqual(vm.errorMessage, BlockNowViewModel.autoUnblockMessage)
        if case .apply = blocker.calls.last {} else { XCTFail("block must still apply") }
    }

    func testRefreshClearsWarningOnceLockEndIsRegistered() throws {
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.excessiveActivities
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        scheduler.failStarts = [.lockEnd]
        vm.refresh()
        XCTAssertEqual(vm.errorMessage, BlockNowViewModel.autoUnblockMessage, "still failing: keep warning")
        scheduler.failStarts = []
        vm.refresh()
        XCTAssertNil(vm.errorMessage)
    }

    func testRefreshClearsWarningAfterLockEnded() throws {
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.excessiveActivities
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        clock = clock.addingTimeInterval(86_400)
        vm.refresh()
        XCTAssertFalse(vm.isBlocking)
        XCTAssertNil(vm.errorMessage)
    }

    func testEditMidLockKeepsAutomaticEndWarning() throws {
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.excessiveActivities
        let vm = makeVM()
        let selection = try SelectionFixtures.selection(apps: 1)
        vm.start(days: 1, selection: selection, webDomains: [])
        vm.targetsChanged(selection: selection, webDomains: ["fb.com"])
        XCTAssertEqual(vm.errorMessage, BlockNowViewModel.autoUnblockMessage)
        clock = clock.addingTimeInterval(86_400)
        vm.targetsChanged(selection: selection, webDomains: [])
        XCTAssertNil(vm.errorMessage, "stale once the lock has ended")
    }

    func testStartWhileLockedKeepsExistingEnd() throws {
        let vm = makeVM()
        let selection = try SelectionFixtures.selection(apps: 1)
        vm.start(days: 30, selection: selection, webDomains: [])
        let end = vm.lockedUntil
        let calls = scheduler.calls
        vm.start(days: 1, selection: selection, webDomains: [])
        XCTAssertEqual(vm.lockedUntil, end)
        XCTAssertEqual(store.read(Date.self, for: .manualBlockUntil), end)
        XCTAssertEqual(scheduler.calls, calls)
    }

    func testExactEndFailureStillKeepsDailyFallbackSilently() throws {
        let vm = makeVM()
        scheduler.failStarts = [.lockEndExact]
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertTrue(vm.isBlocking)
        XCTAssertNil(vm.errorMessage, "daily check still ends the lock")
        if case .start(.lockEnd, _) = scheduler.calls.last {} else { XCTFail("daily fallback registered") }
    }

    func testEmptyingTargetsWhileLockedKeepsBlockNowOn() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        vm.targetsChanged(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertTrue(vm.isBlocking)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), true)
    }

    func testRefreshAfterLockEndedTurnsOffAndClears() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        clock = clock.addingTimeInterval(86_400 + 3_600)
        XCTAssertFalse(vm.isActive(at: clock), "shown off as soon as the end passes")
        vm.refresh()
        XCTAssertFalse(vm.isBlocking)
        XCTAssertNil(vm.lockedUntil)
        XCTAssertEqual(blocker.calls.last, .clear)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
        XCTAssertEqual(scheduler.calls.last, .stop(DeviceActivityName.lockEndActivities))
    }

    /// #16: the monitor ends the lock while the app is open (flag off, end removed).
    func testLockEndedByMonitorWhileOpenShowsOff() throws {
        let vm = makeVM()
        vm.start(days: 1, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        clock = clock.addingTimeInterval(86_400)
        ScheduledBlockHandler(store: store, blocker: FakeBlocker())
            .intervalDidStart(.lockEnd, now: clock, calendar: ScheduleTests.utc)
        XCTAssertTrue(vm.isBlocking, "cached until the next refresh")
        XCTAssertFalse(vm.isActive(at: clock), "toggle must not flip back on")
    }

    func testRefreshMidLockReRegistersLockEnd() throws {
        makeVM().start(days: 2, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        let relaunched = makeVM()
        clock = clock.addingTimeInterval(86_400)
        relaunched.refresh()
        XCTAssertTrue(relaunched.isBlocking)
        let end = ScheduleTests.at(12, 0).addingTimeInterval(2 * 86_400)
        XCTAssertEqual(relaunched.lockedUntil, end)
        XCTAssertEqual(scheduler.calls.suffix(3), [.stop(DeviceActivityName.lockEndActivities),
                                                   .start(.lockEnd, BlockLock.endSchedule(for: end, calendar: ScheduleTests.utc)),
                                                   .start(.lockEndExact, BlockLock.exactEndSchedule(for: end, calendar: ScheduleTests.utc))])
    }
}
