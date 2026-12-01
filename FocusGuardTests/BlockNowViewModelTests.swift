import FamilyControls
import XCTest

final class FakeBlocker: Blocking {
    enum Call: Equatable { case apply(BlockPlan), clear }
    private(set) var calls: [Call] = []
    func apply(_ plan: BlockPlan) { calls.append(.apply(plan)) }
    func clear() { calls.append(.clear) }
}

@MainActor
final class BlockNowViewModelTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!
    private var blocker: FakeBlocker!

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
        blocker = FakeBlocker()
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private var clock = ScheduleTests.at(12, 0)

    private func makeVM() -> BlockNowViewModel {
        BlockNowViewModel(shields: ScheduledBlockHandler(store: store, blocker: blocker, isAuthorized: { true }),
                          store: store, calendar: { ScheduleTests.utc }, now: { [unowned self] in self.clock })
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
        vm.setBlocking(true, selection: selection, webDomains: WebDomainList.defaults)
        XCTAssertTrue(vm.isBlocking)
        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: selection, webDomains: WebDomainList.defaults))])
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), true)
    }

    func testTurningOffClearsAndPersists() throws {
        let vm = makeVM()
        vm.setBlocking(true, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        vm.setBlocking(false, selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(blocker.calls.last, .clear)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testNothingToBlockRefusesAndStaysOff() {
        let vm = makeVM()
        vm.setBlocking(true, selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(vm.errorMessage, BlockNowViewModel.nothingToBlockMessage)
        XCTAssertTrue(blocker.calls.isEmpty)
        XCTAssertNil(store.read(Bool.self, for: .manualBlockActive))
    }

    func testWebOnlyBlockIsAllowed() {
        let vm = makeVM()
        vm.setBlocking(true, selection: FamilyActivitySelection(), webDomains: ["facebook.com"])
        XCTAssertTrue(vm.isBlocking)
    }

    func testErrorClearedOnNextToggle() throws {
        let vm = makeVM()
        vm.setBlocking(true, selection: FamilyActivitySelection(), webDomains: [])
        vm.setBlocking(true, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        XCTAssertNil(vm.errorMessage)
    }

    func testStateSurvivesRelaunchWithoutReapplying() throws {
        makeVM().setBlocking(true, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        let callsBefore = blocker.calls.count
        let relaunched = makeVM()
        XCTAssertTrue(relaunched.isBlocking)
        XCTAssertEqual(blocker.calls.count, callsBefore, "system store keeps shields; no re-apply on launch")
    }

    func testEditWhileBlockingReappliesNewPlan() throws {
        let vm = makeVM()
        vm.setBlocking(true, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        let edited = try SelectionFixtures.selection(apps: 2)
        vm.targetsChanged(selection: edited, webDomains: ["fb.com"])
        XCTAssertEqual(blocker.calls.last, .apply(BlockPlan(selection: edited, webDomains: ["fb.com"])))
        XCTAssertTrue(vm.isBlocking)
    }

    func testEditingTargetsClearsRefusalMessage() throws {
        let vm = makeVM()
        vm.setBlocking(true, selection: FamilyActivitySelection(), webDomains: [])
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

    func testEditThatEmptiesTargetsTurnsBlockOff() throws {
        let vm = makeVM()
        vm.setBlocking(true, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        vm.targetsChanged(selection: FamilyActivitySelection(), webDomains: [])
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(blocker.calls.last, .clear)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
    }

    func testTurningOffInsideWindowKeepsScheduleShields() throws {
        insideWindow()
        let selection = try SelectionFixtures.selection(apps: 2)
        let vm = makeVM()
        vm.setBlocking(true, selection: selection, webDomains: [])
        vm.setBlocking(false, selection: selection, webDomains: [])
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

    func testAccessLostTurnsBlockNowOffAndClears() throws {
        let vm = makeVM()
        vm.setBlocking(true, selection: try SelectionFixtures.selection(apps: 1), webDomains: [])
        vm.accessLost()
        XCTAssertFalse(vm.isBlocking)
        XCTAssertEqual(store.read(Bool.self, for: .manualBlockActive), false)
        XCTAssertEqual(blocker.calls.last, .clear)
        XCTAssertFalse(makeVM().isBlocking, "stays off after relaunch")
    }

    func testAccessLostWhenOffDoesNothing() {
        makeVM().accessLost()
        XCTAssertTrue(blocker.calls.isEmpty)
    }

    func testAccessLostKeepsSavedSchedule() {
        insideWindow()
        makeVM().accessLost()
        XCTAssertEqual(store.read(Schedule.self, for: .schedule)?.isEnabled, true)
    }
}
