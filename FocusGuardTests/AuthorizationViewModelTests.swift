import Combine
import FamilyControls
import XCTest

@MainActor
final class FakeAuthorizationClient: AuthorizationClient {
    let subject: CurrentValueSubject<AuthorizationStatus, Never>
    var result: Result<AuthorizationStatus, Error> = .success(.approved)
    var requestCount = 0
    var gate: CheckedContinuation<Void, Never>?
    var holdRequests = false

    init(_ status: AuthorizationStatus) { subject = CurrentValueSubject(status) }

    var status: AuthorizationStatus { subject.value }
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
    private var store: AppGroupStore!

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        store = AppGroupStore(defaults: UserDefaults(suiteName: suiteName))
    }

    override func tearDown() async throws {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    func testInitialStateMirrorsSystemStatus() {
        XCTAssertEqual(AuthorizationViewModel(client: FakeAuthorizationClient(.notDetermined), store: store).state, .notDetermined)
        XCTAssertEqual(AuthorizationViewModel(client: FakeAuthorizationClient(.denied), store: store).state, .denied)
        XCTAssertEqual(AuthorizationViewModel(client: FakeAuthorizationClient(.approved), store: store).state, .approved)
    }

    func testApprovalMovesToApprovedAndPersistsFlag() async {
        let client = FakeAuthorizationClient(.notDetermined)
        let vm = AuthorizationViewModel(client: client, store: store)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .approved)
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isRequesting)
        XCTAssertEqual(store.read(Bool.self, for: .hadAuthorization), true)
    }

    func testUserCancelStaysNotDeterminedWithoutError() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(FamilyControlsError.authorizationCanceled)
        let vm = AuthorizationViewModel(client: client, store: store)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .notDetermined)
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isRevoked)
    }

    func testDenialShowsDeniedNotRevoked() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .success(.denied)
        let vm = AuthorizationViewModel(client: client, store: store)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .denied)
        XCTAssertFalse(vm.isRevoked)
    }

    func testFailureSurfacesMessage() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(FamilyControlsError.restricted)
        let vm = AuthorizationViewModel(client: client, store: store)
        await vm.requestAuthorization()
        XCTAssertEqual(vm.state, .notDetermined)
        XCTAssertNotNil(vm.errorMessage)
    }

    func testNonFamilyControlsErrorStillSurfacesMessage() async {
        struct Boom: Error {}
        let client = FakeAuthorizationClient(.notDetermined)
        client.result = .failure(Boom())
        let vm = AuthorizationViewModel(client: client, store: store)
        await vm.requestAuthorization()
        XCTAssertNotNil(vm.errorMessage)
    }

    func testRevokeWhileRunningIsDetected() {
        let client = FakeAuthorizationClient(.approved)
        let vm = AuthorizationViewModel(client: client, store: store)
        client.subject.send(.denied)
        XCTAssertEqual(vm.state, .denied)
        XCTAssertTrue(vm.isRevoked)
    }

    func testRevokeDetectedOnRefreshAfterRelaunch() {
        store.write(true, for: .hadAuthorization)        // approved in an earlier launch
        let client = FakeAuthorizationClient(.notDetermined)
        let vm = AuthorizationViewModel(client: client, store: store)
        XCTAssertTrue(vm.isRevoked)
        client.subject.value = .approved                   // re-granted in Settings
        vm.refresh()
        XCTAssertEqual(vm.state, .approved)
        XCTAssertFalse(vm.isRevoked)
    }

    func testConcurrentRequestsCollapseToOne() async {
        let client = FakeAuthorizationClient(.notDetermined)
        client.holdRequests = true
        let vm = AuthorizationViewModel(client: client, store: store)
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
        let vm = AuthorizationViewModel(client: client, store: store)
        await vm.requestAuthorization()
        XCTAssertEqual(client.requestCount, 0)
    }

    func testApprovedWithDataAccessCountsAsApproved() throws {
        guard #available(iOS 26.4, *) else { throw XCTSkip("needs iOS 26.4 runtime") }
        XCTAssertEqual(AuthorizationViewModel.map(.approvedWithDataAccess), .approved)
    }

    func testEveryKnownErrorMapsToMessageExceptCancel() {
        let errors: [FamilyControlsError] = [.restricted, .unavailable, .invalidAccountType,
                                             .invalidArgument, .authorizationConflict,
                                             .networkError, .authenticationMethodUnavailable]
        for error in errors {
            XCTAssertNotNil(AuthorizationViewModel.message(for: error), "\(error)")
        }
        XCTAssertNil(AuthorizationViewModel.message(for: FamilyControlsError.authorizationCanceled))
    }
}
