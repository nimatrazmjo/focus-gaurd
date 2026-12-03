import DeviceActivity
import FamilyControls
import XCTest

final class FakeScheduler: ActivityScheduling {
    enum Call: Equatable { case start(DeviceActivityName, DeviceActivitySchedule), stop([DeviceActivityName]) }
    private(set) var calls: [Call] = []
    var failNextStart: Error?
    /// Activities whose start always throws.
    var failStarts: Set<DeviceActivityName> = []

    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws {
        if failStarts.contains(activity) { throw DeviceActivityCenter.MonitoringError.invalidDateComponents }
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
    private var cal = ScheduleTests.utc

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
        scheduler = FakeScheduler()
        blocker = FakeBlocker()
        clock = ScheduleTests.at(12, 0)
        cal = ScheduleTests.utc
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeVM() -> ScheduleViewModel {
        ScheduleViewModel(scheduler: scheduler,
                          shields: ScheduledBlockHandler(store: store, blocker: blocker), store: store,
                          calendar: { [unowned self] in self.cal }, now: { [unowned self] in self.clock })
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
        XCTAssertEqual(blocker.calls, [.clear], "noon is outside 22–07: nothing to shield")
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

    func testMovingWindowAwayFromNowIsRefusedDuringWindow() {
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))
        vm.save()                                         // inside → applied, now locked (F012)
        let applied = blocker.calls.last
        set(vm, (20, 0), (21, 0))
        vm.save()                                         // would unblock → refused
        XCTAssertEqual(blocker.calls.last, applied)
        XCTAssertEqual(vm.saved.startMinutes, 11 * 60)
        XCTAssertNotNil(vm.errorMessage)
    }

    func testDisablingWhileInsideClearsButKeepsManualBlock() {
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))
        vm.save()
        store.write(true, for: .manualBlockActive)
        clock = ScheduleTests.at(13, 30)                   // window over → schedule unlocked (F012)
        vm.isEnabled = false
        vm.save()
        XCTAssertEqual(scheduler.calls.last, .stop([.dailyFocus]))
        XCTAssertNotEqual(blocker.calls.last, .clear, "manual Block now must survive")
        XCTAssertFalse(vm.saved.isEnabled)
    }

    func testDisablingOutsideWindowNeverApplies() {
        let vm = makeVM()
        set(vm, (20, 0), (21, 0))
        vm.save()
        vm.isEnabled = false
        vm.save()
        XCTAssertEqual(blocker.calls, [.clear, .clear])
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

    func testTimeZoneChangeAfterLaunchStoresWhatTheUserPicked() {
        let vm = makeVM()                                  // launched in UTC
        var tokyo = ScheduleTests.utc
        tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        cal = tokyo                                        // user travels / changes zone
        vm.isEnabled = true
        vm.start = tokyo.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 22, minute: 0))!
        vm.end = tokyo.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 6, minute: 0))!
        vm.save()
        XCTAssertEqual(vm.saved, Schedule(startMinutes: 1320, endMinutes: 360, isEnabled: true))
        XCTAssertEqual(tokyo.component(.hour, from: vm.start), 22, "picker shows the saved wall-clock time in the new zone")
    }

    func testSavedTimesAreNotShiftedByZoneOrDSTAtLaunch() {
        store.write(Schedule(startMinutes: 150, endMinutes: 420, isEnabled: true), for: .schedule)
        var ny = ScheduleTests.utc
        ny.timeZone = TimeZone(identifier: "America/New_York")!
        cal = ny
        clock = ny.date(from: DateComponents(year: 2026, month: 3, day: 8, hour: 12))!   // US spring-forward day
        let vm = makeVM()
        XCTAssertEqual(vm.draft, vm.saved, "02:30 must not become 03:00 just by launching")
        XCTAssertFalse(vm.hasChanges)
    }

    func testDisablingAfterWindowClears() {
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))
        vm.save()                                          // now = 12:00 → applied
        clock = ScheduleTests.at(13, 30)                   // inside the window it is locked (F012)
        vm.isEnabled = false
        vm.save()
        XCTAssertEqual(blocker.calls.last, .clear)
    }

    func testResavingWindowThatStillContainsNowKeepsShields() {
        let vm = makeVM()
        set(vm, (11, 0), (13, 0))
        vm.save()
        set(vm, (11, 30), (14, 0))
        vm.save()
        guard case .apply = blocker.calls.last else { return XCTFail("last call must be apply, got \(String(describing: blocker.calls.last))") }
        XCTAssertFalse(blocker.calls.contains(.clear))
    }

    func testFailedFirstEnableRegistersNothing() {
        let vm = makeVM()                                  // saved = disabled default
        set(vm, (8, 0), (9, 0))
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.unauthorized
        vm.save()
        XCTAssertFalse(scheduler.calls.contains { if case .start = $0 { return true } else { return false } },
                       "a disabled previous schedule must not be re-registered")
        XCTAssertEqual(vm.saved, .default)
    }

    func testDisablingWorksEvenWithInvalidDraftTimes() {
        let vm = makeVM()
        set(vm, (20, 0), (21, 0))
        vm.save()
        set(vm, (10, 0), (10, 5), enabled: false)          // invalid window, but turning off
        vm.save()
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.saved.isEnabled)
    }

    func testResumeWithDisabledScheduleRegistersNothingButReappliesBlockNow() {
        store.write(true, for: .manualBlockActive)          // revoked + re-granted while killed
        makeVM().resume()
        XCTAssertTrue(scheduler.calls.isEmpty)
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults))])
    }

    func testResumeSuccessClearsOldError() {
        store.write(Schedule(startMinutes: 20 * 60, endMinutes: 21 * 60, isEnabled: true), for: .schedule)
        let vm = makeVM()
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.unauthorized
        vm.resume()
        XCTAssertNotNil(vm.errorMessage)
        vm.resume()
        XCTAssertNil(vm.errorMessage)
    }

    func testResumeReRegistersSavedScheduleAndReconciles() {
        let saved = Schedule(startMinutes: 11 * 60, endMinutes: 13 * 60, isEnabled: true)
        store.write(saved, for: .schedule)
        let vm = makeVM()                                  // now = 12:00, inside
        vm.resume()
        XCTAssertEqual(scheduler.calls, [.stop([.dailyFocus]), .start(.dailyFocus, saved.deviceActivitySchedule)])
        XCTAssertEqual(blocker.calls, [.apply(BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults))])
        XCTAssertNil(vm.errorMessage)
    }

    func testResumeFailureShowsErrorButStillReconciles() {
        store.write(Schedule(startMinutes: 20 * 60, endMinutes: 21 * 60, isEnabled: true), for: .schedule)
        let vm = makeVM()
        scheduler.failNextStart = DeviceActivityCenter.MonitoringError.unauthorized
        vm.resume()
        XCTAssertEqual(vm.errorMessage, ScheduleViewModel.message(for: DeviceActivityCenter.MonitoringError.unauthorized))
        XCTAssertEqual(blocker.calls, [.clear])
    }

    func testSpecificMonitoringMessages() {
        XCTAssertEqual(ScheduleViewModel.message(for: DeviceActivityCenter.MonitoringError.unauthorized),
                       "Screen Time access is needed to schedule blocking.")
        XCTAssertEqual(ScheduleViewModel.message(for: DeviceActivityCenter.MonitoringError.excessiveActivities),
                       "Too many schedules are registered on this device.")
    }

    func testMinutesDateRoundTrip() {
        for m in [0, 1, 59, 60, 721, 1439] {
            let d = ScheduleViewModel.date(minutes: m, calendar: cal, now: clock)
            XCTAssertEqual(ScheduleViewModel.minutes(of: d, calendar: cal), m)
        }
    }

    // MARK: - F012 lock

    func testScheduleLockedDuringItsWindow() {
        let vm = makeVM()
        set(vm, (11, 0), (14, 0))
        vm.save()
        XCTAssertEqual(vm.lockedUntil, ScheduleTests.at(14, 0))
        let calls = scheduler.calls
        vm.isEnabled = false
        vm.save()
        XCTAssertTrue(vm.saved.isEnabled, "can't disable inside the window")
        XCTAssertNotNil(vm.errorMessage)
        XCTAssertEqual(scheduler.calls, calls)
        clock = ScheduleTests.at(15, 0)
        XCTAssertNil(vm.lockedUntil)
        vm.save()
        XCTAssertFalse(vm.saved.isEnabled, "allowed once the window ended")
    }
}
