import DeviceActivity
import XCTest

final class FakeScheduler: ActivityScheduling {
    enum Call: Equatable { case start(DeviceActivityName, DeviceActivitySchedule), stop([DeviceActivityName]) }
    private(set) var calls: [Call] = []
    var failNextStart: Error?

    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws {
        if let error = failNextStart {
            failNextStart = nil
            throw error
        }
        calls.append(.start(activity, schedule))
    }

    func stopMonitoring(_ activities: [DeviceActivityName]) { calls.append(.stop(activities)) }
}

@MainActor
final class ScheduleViewModelTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!
    private var scheduler: FakeScheduler!
    private var blocker: FakeBlocker!
    private var clock = ScheduleTests.at(12, 0)
    private let cal = ScheduleTests.utc

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
        scheduler = FakeScheduler()
        blocker = FakeBlocker()
        clock = ScheduleTests.at(12, 0)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeVM() -> ScheduleViewModel {
        ScheduleViewModel(scheduler: scheduler, blocker: blocker, store: store, calendar: cal, now: { [unowned self] in self.clock })
    }

    private func set(_ vm: ScheduleViewModel, _ start: (Int, Int), _ end: (Int, Int), enabled: Bool = true) {
        vm.isEnabled = enabled
        vm.start = ScheduleTests.at(start.0, start.1)
        vm.end = ScheduleTests.at(end.0, end.1)
    }

    func testFreshInstallLoadsDisabledDefaultWithoutChanges() {
        let vm = makeVM()
        XCTAssertEqual(vm.saved, .default)
        XCTAssertEqual(vm.draft, .default)
        XCTAssertFalse(vm.hasChanges)
        XCTAssertTrue(scheduler.calls.isEmpty, "loading never touches DeviceActivity")
    }

    func testSaveEnabledRegistersDailyScheduleAndPersists() {
        let vm = makeVM()
        set(vm, (22, 0), (7, 0))
        XCTAssertTrue(vm.hasChanges)
        vm.save()
        let expected = Schedule(startMinutes: 1320, endMinutes: 420, isEnabled: true)
        XCTAssertEqual(scheduler.calls, [.stop([.dailyFocus]), .start(.dailyFocus, expected.deviceActivitySchedule)])
        XCTAssertEqual(vm.saved, expected)
        XCTAssertFalse(vm.hasChanges)
        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(store.read(Schedule.self, for: .schedule), expected)
        XCTAssertEqual(makeVM().saved, expected, "survives relaunch")
        XCTAssertTrue(blocker.calls.isEmpty, "noon is outside 22–07")
    }

    func testInvalidScheduleShowsErrorAndChangesNothing() {
        let vm = makeVM()
        set(vm, (10, 0), (10, 10))
        vm.save()
        XCTAssertEqual(vm.errorMessage, ScheduleViewModel.message(for: Schedule.ValidationError.tooShort))
        XCTAssertTrue(scheduler.calls.isEmpty)
        XCTAssertEqual(vm.saved, .default)
        XCTAssertNil(store.read(Schedule.self, for: .schedule))
    }

    func testSavingWhileInsideNewWindowAppliesImmediately() throws {
        let selection = try SelectionFixtures.selection(apps: 2)
        store.write(selection, for: .selection)
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))                         // now = 12:00
        vm.save()
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: selection, webDomains: WebDomainList.defaults))])
    }

    func testMovingWindowAwayFromNowClears() {
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))
        vm.save()                                         // inside → applied
        set(vm, (20, 0), (21, 0))
        vm.save()                                         // no longer inside → cleared
        XCTAssertEqual(blocker.calls.last, .clear)
    }

    func testDisablingWhileInsideClearsButKeepsManualBlock() {
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))
        vm.save()
        store.write(true, for: .manualBlockActive)
        vm.isEnabled = false
        vm.save()
        XCTAssertEqual(scheduler.calls.last, .stop([.dailyFocus]))
        XCTAssertNotEqual(blocker.calls.last, .clear, "manual Block now must survive")
        XCTAssertFalse(vm.saved.isEnabled)
    }

    func testDisablingOutsideWindowDoesNotTouchShields() {
        let vm = makeVM()
        set(vm, (20, 0), (21, 0))
        vm.save()
        vm.isEnabled = false
        vm.save()
        XCTAssertTrue(blocker.calls.isEmpty)
        XCTAssertEqual(scheduler.calls.last, .stop([.dailyFocus]))
    }

    func testMonitoringFailureKeepsOldScheduleAndReRegistersIt() {
        let vm = makeVM()
        set(vm, (20, 0), (21, 0))
        vm.save()
        let old = vm.saved
        set(vm, (8, 0), (9, 0))
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.excessiveActivities
        vm.save()
        XCTAssertEqual(vm.errorMessage, ScheduleViewModel.message(for: DeviceActivityCenter.MonitoringError.excessiveActivities))
        XCTAssertEqual(vm.saved, old)
        XCTAssertEqual(store.read(Schedule.self, for: .schedule), old)
        XCTAssertEqual(scheduler.calls.last, .start(.dailyFocus, old.deviceActivitySchedule), "old schedule restored")
        XCTAssertTrue(vm.hasChanges, "the user's edit is kept to retry")
    }

    func testSuccessfulSaveClearsPreviousError() {
        let vm = makeVM()
        set(vm, (10, 0), (10, 5))
        vm.save()
        set(vm, (10, 0), (11, 0))
        vm.save()
        XCTAssertNil(vm.errorMessage)
    }

    func testSummaryDescribesSavedScheduleAndPendingEdits() {
        let vm = makeVM()
        XCTAssertEqual(vm.summary, "No schedule is active.")
        set(vm, (22, 0), (7, 0))
        XCTAssertEqual(vm.summary, "No schedule is active. Unsaved changes.")
        vm.save()
        // DateFormatter inserts U+202F before AM/PM, so build the expectation with the same formatter.
        let start = ScheduleViewModel.timeText(1320, calendar: cal)
        let end = ScheduleViewModel.timeText(420, calendar: cal)
        XCTAssertTrue(start.hasPrefix("10:00") && end.hasPrefix("7:00"), "\(start) / \(end)")
        XCTAssertEqual(vm.summary, "Blocks every day \(start) – \(end) (overnight).")
    }

    func testEveryMonitoringErrorHasDistinctMessage() {
        let errors: [DeviceActivityCenter.MonitoringError] = [.unauthorized, .intervalTooShort, .intervalTooLong,
                                                              .invalidDateComponents, .excessiveActivities]
        XCTAssertEqual(Set(errors.map(ScheduleViewModel.message(for:))).count, errors.count)
        struct Other: Error {}
        XCTAssertFalse(ScheduleViewModel.message(for: Other()).isEmpty)
    }

    func testMinutesDateRoundTrip() {
        for m in [0, 1, 59, 60, 721, 1439] {
            let d = ScheduleViewModel.date(minutes: m, calendar: cal, now: clock)
            XCTAssertEqual(ScheduleViewModel.minutes(of: d, calendar: cal), m)
        }
    }
}
