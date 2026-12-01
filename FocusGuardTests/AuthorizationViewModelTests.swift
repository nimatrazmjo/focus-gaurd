import Combine
import FamilyControls
import XCTest

@MainActor
final class FakeAuthorizationClient: AuthorizationClient {
    let subject: CurrentValueSubject<AuthorizationStatus, Never>
    /// When set, `status` reports this WITHOUT publishing — models the system changing while
    /// the app is suspended, which only `refresh()` can observe.
    var silentStatus: AuthorizationStatus?
    var result: Result<AuthorizationStatus, Error> = .success(.approved)
    var requestCount = 0
    var gate: CheckedContinuation<Void, Never>?
    var holdRequests = false

    init(_ status: AuthorizationStatus) { subject = CurrentValueSubject(status) }

    var status: AuthorizationStatus { silentStatus ?? subject.value }
    var statusPublisher: AnyPublisher<AuthorizationStatus, Never> { subject.eraseToAnyPublisher() }

    func requestIndividualAuthorization() async throws {
        requestCount += 1
        if holdRequests { await withCheckedContinuation { gate = $0 } }
        switch result {
        case .success(let status): subject.send(status)
        case .failure(let error): throw error
        }
    }
}

@MainActor
final class AuthorizationViewModelTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    /// Publisher deliveries hop through DispatchQueue.main; let queued blocks run.
    private func drainMain() async {
        await withCheckedContinuation { c in DispatchQueue.main.async { c.resume() } }
    }

    private func makeVM(_ client: FakeAuthorizationClient, settle: Duration = .seconds(60)) -> AuthorizationViewModel {
        AuthorizationViewModel(client: client, store: store, settleDelay: settle)
    }

    func testInitialStateMirrorsSystemStatus() {
        XCTAssertEqual(makeVM(FakeAuthorizationClient(.notDetermined)).state, .notDetermined)
        XCTAssertEqual(makeVM(FakeAuthorizationClient(.denied)).state, .denied)
        XCTAssertEqual(makeVM(FakeAuthorizationClient(.approved)).state, .approved)
    }

    func testApprovalMovesToApprovedAndPersistsFlag() async {
        let vm = makeVM(FakeAuthorizationClient(.notDetermined))
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .approved)
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isRequesting)
        XCTAssertEqual(store.read(Bool.self, for: .hadAuthorization), true)
    }

    func testUserCancelStaysNotDeterminedWithoutError() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(FamilyControlsError.authorizationCanceled)
        let vm = makeVM(client)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .notDetermined)
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isRevoked)
    }

    func testDenialShowsDeniedNotRevoked() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .success(.denied)
        let vm = makeVM(client)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .denied)
        XCTAssertFalse(vm.isRevoked)
    }

    func testFailureSurfacesMessage() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(FamilyControlsError.restricted)
        let vm = makeVM(client)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .notDetermined)
        XCTAssertNotNil(vm.errorMessage)
    }

    func testNonFamilyControlsErrorStillSurfacesMessage() async {
        struct Boom: Error {}
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(Boom())
        let vm = makeVM(client)
        await vm.requestAuthorization()
        XCTAssertNotNil(vm.errorMessage)
    }

    func testRevokeWhileRunningIsDetectedViaPublisher() async {
        let client = FakeAuthorizationClient(.approved)
        let vm = makeVM(client)
        client.subject.send(.denied)
        await drainMain()
        XCTAssertEqual(vm.state, .denied)
        XCTAssertTrue(vm.isRevoked)
    }

    func testRefreshDetectsRevokeThatWasNeverPublished() {
        let client = FakeAuthorizationClient(.approved)
        let vm = makeVM(client)
        client.silentStatus = .denied                      // changed while app suspended
        XCTAssertEqual(vm.state, .approved)                // nothing published
        vm.refresh()                                       // scenePhase .active
        XCTAssertEqual(vm.state, .denied)
        XCTAssertTrue(vm.isRevoked)
    }

    func testRefreshPicksUpRegrantAfterRevoke() {
        let client = FakeAuthorizationClient(.denied)
        store.write(true, for: .hadAuthorization)
        let vm = makeVM(client)
        XCTAssertTrue(vm.isRevoked)
        client.silentStatus = .approved                    // re-granted in Settings
        vm.refresh()
        XCTAssertEqual(vm.state, .approved)
        XCTAssertFalse(vm.isRevoked)
    }

    func testReturnFromBackgroundClearsStaleError() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(FamilyControlsError.authenticationMethodUnavailable)
        let vm = makeVM(client)
        await vm.requestAuthorization()
        XCTAssertNotNil(vm.errorMessage)
        vm.refresh(returningFromBackground: true)          // user set a passcode, came back
        XCTAssertNil(vm.errorMessage)
    }

    func testActivationWithoutBackgroundKeepsFreshError() async {
        // The system sheet closing yields inactive→active AFTER the request threw.
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(FamilyControlsError.networkError)
        let vm = makeVM(client)
        await vm.requestAuthorization()
        vm.refresh(returningFromBackground: false)
        XCTAssertNotNil(vm.errorMessage)
    }

    func testCheckingIgnoresUnsettledNotDeterminedFromPublisherAndRefresh() async {
        store.write(true, for: .hadAuthorization)
        let client = FakeAuthorizationClient(.notDetermined)
        let vm = makeVM(client)
        await drainMain()                                  // initial @Published emission delivered
        vm.refresh()                                       // launch-time .active
        XCTAssertEqual(vm.state, .checking)
        XCTAssertFalse(vm.isRevoked)
    }

    func testOffMainPublishIsDeliveredOnMainThread() async {
        let client = FakeAuthorizationClient(.approved)
        let vm = makeVM(client)
        await drainMain()
        let delivered = expectation(description: "state change")
        var onMain: Bool?
        let observer = vm.$state.dropFirst().sink { _ in
            onMain = Thread.isMainThread
            delivered.fulfill()
        }
        let subject = client.subject
        DispatchQueue.global().async { subject.send(.denied) }   // system thread is undocumented
        await fulfillment(of: [delivered], timeout: 2)
        XCTAssertEqual(onMain, true)
        withExtendedLifetime(observer) {}
    }

    func testRelaunchWithPriorApprovalWaitsInsteadOfFlashingRevoked() async {
        store.write(true, for: .hadAuthorization)
        let client = FakeAuthorizationClient(.notDetermined)   // system not settled yet
        let vm = makeVM(client)
        XCTAssertEqual(vm.state, .checking)
        XCTAssertFalse(vm.isRevoked)
        client.subject.send(.approved)                     // system publishes real status
        await drainMain()
        XCTAssertEqual(vm.state, .approved)
    }

    func testRelaunchSettlesToRevokedWhenStatusStaysNotDetermined() async throws {
        store.write(true, for: .hadAuthorization)
        let vm = makeVM(FakeAuthorizationClient(.notDetermined), settle: .milliseconds(50))
        XCTAssertEqual(vm.state, .checking)
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertEqual(vm.state, .notDetermined)
        XCTAssertTrue(vm.isRevoked)
    }

    func testRelaunchWithPriorApprovalAndDeniedIsRevokedImmediately() {
        store.write(true, for: .hadAuthorization)
        let vm = makeVM(FakeAuthorizationClient(.denied))
        XCTAssertEqual(vm.state, .denied)
        XCTAssertTrue(vm.isRevoked)
    }

    func testConcurrentRequestsCollapseToOne() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.holdRequests = true
        let vm = makeVM(client)
        let first = Task { await vm.requestAuthorization() }
        while client.gate == nil { await Task.yield() }
        XCTAssertTrue(vm.isRequesting)
        await vm.requestAuthorization()                    // second tap while in flight
        client.gate?.resume()
        await first.value
        XCTAssertEqual(client.requestCount, 1)
        XCTAssertEqual(vm.state, .approved)
    }

    func testAlreadyApprovedDoesNotRequestAgain() async {
        let client = FakeAuthorizationClient(.approved)
        let vm = makeVM(client)
        await vm.requestAuthorization()
        XCTAssertEqual(client.requestCount, 0)
    }

    func testApprovedWithDataAccessCountsAsApproved() throws {
        // Runtime-pending: needs an iOS 26.4+ simulator runtime (not installed) or device.
        guard #available(iOS 26.4, *) else { throw XCTSkip("needs iOS 26.4 runtime") }
        XCTAssertEqual(AuthorizationViewModel.map(.approvedWithDataAccess), .approved)
    }

    func testEveryKnownErrorMapsToMessageExceptCancel() {
        var errors: [FamilyControlsError] = [.restricted, .unavailable, .invalidAccountType,
                                             .invalidArgument, .authorizationConflict,
                                             .networkError, .authenticationMethodUnavailable]
        if #available(iOS 26.4, *) { errors.append(.unauthorized) }
        for error in errors {
            XCTAssertNotNil(AuthorizationViewModel.message(for: error), "\(error)")
        }
        XCTAssertNil(AuthorizationViewModel.message(for: FamilyControlsError.authorizationCanceled))
    }
}
