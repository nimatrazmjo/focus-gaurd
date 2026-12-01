import Combine
import FamilyControls
import Foundation

/// Drives onboarding: requests `.individual` Screen Time authorization and tracks
/// approved / denied / revoked. "Revoked" = was approved before, not approved now.
@MainActor
final class AuthorizationViewModel: ObservableObject {
    enum State: Equatable {
        /// Waiting for the system to settle. AuthorizationCenter can report `.notDetermined`
        /// right after launch before publishing the real status; when we were approved before,
        /// don't flash "access turned off" during that window.
        case checking
        case notDetermined
        case denied
        case approved
    }

    @Published private(set) var state: State
    @Published private(set) var isRequesting = false
    @Published private(set) var errorMessage: String?

    private let client: AuthorizationClient
    private let store: AppGroupStore
    private var cancellable: AnyCancellable?
    private var settleTask: Task<Void, Never>?

    init(client: AuthorizationClient, store: AppGroupStore, settleDelay: Duration = .seconds(1.5)) {
        self.client = client
        self.store = store
        let initial = Self.map(client.status)
        let hadAuthorization = store.read(Bool.self, for: .hadAuthorization) ?? false
        self.state = (initial == .notDetermined && hadAuthorization) ? .checking : initial
        recordApprovalIfNeeded()
        // The system publisher's thread is undocumented: hop to main before touching state.
        cancellable = client.statusPublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in self?.apply(status) }
        if state == .checking {
            settleTask = Task { [weak self] in
                try? await Task.sleep(for: settleDelay)
                guard !Task.isCancelled else { return }
                self?.settle()
            }
        }
    }

    deinit { settleTask?.cancel() }

    /// Approved earlier (persisted in the App Group) but not approved now.
    var isRevoked: Bool {
        state != .approved && state != .checking
            && (store.read(Bool.self, for: .hadAuthorization) ?? false)
    }

    func requestAuthorization() async {
        guard !isRequesting, state != .approved else { return }
        isRequesting = true
        errorMessage = nil
        defer { isRequesting = false }
        do {
            try await client.requestIndividualAuthorization()
            Log.app.info("authorization request succeeded")
        } catch {
            Log.app.error("authorization request failed: \(String(describing: error), privacy: .public)")
            errorMessage = Self.message(for: error)
        }
        settle()
    }

    /// Re-read status on scene activation. Only a return from the background clears a stale
    /// error (the user may have fixed its cause in Settings, e.g. set a passcode). Plain
    /// inactive→active — e.g. the Screen Time sheet or Face ID closing — must keep the error
    /// the request just produced.
    func refresh(returningFromBackground: Bool = false) {
        if returningFromBackground && !isRequesting { errorMessage = nil }
        apply(client.status)
    }

    private func apply(_ status: AuthorizationStatus) {
        let newState = Self.map(status)
        // While checking, a `.notDetermined` report is the unsettled value — wait for more.
        if state == .checking && newState == .notDetermined { return }
        transition(to: newState)
    }

    /// Accept whatever the system reports now, even `.notDetermined`.
    private func settle() {
        transition(to: Self.map(client.status))
    }

    private func transition(to newState: State) {
        settleTask?.cancel()
        settleTask = nil
        guard newState != state else { return }
        Log.app.info("authorization state -> \(String(describing: newState), privacy: .public)")
        state = newState
        if newState == .approved { errorMessage = nil }
        recordApprovalIfNeeded()
    }

    private func recordApprovalIfNeeded() {
        if state == .approved { store.write(true, for: .hadAuthorization) }
    }

    static func map(_ status: AuthorizationStatus) -> State {
        switch status {
        case .approved, .approvedWithDataAccess: return .approved   // latter: iOS 26.4+
        case .denied: return .denied
        case .notDetermined: return .notDetermined
        @unknown default: return .notDetermined
        }
    }

    /// User-facing text for a failed request; nil when the user simply cancelled.
    static func message(for error: Error) -> String? {
        guard let error = error as? FamilyControlsError else {
            return "Screen Time access could not be requested. Please try again."
        }
        switch error {
        case .authorizationCanceled:
            return nil
        case .restricted:
            return "Screen Time is restricted on this device (e.g. by a profile or parent)."
        case .unavailable:
            return "Screen Time is unavailable. Make sure it's turned on in Settings."
        case .invalidAccountType:
            return "This Apple Account can't grant Screen Time access."
        case .invalidArgument:
            return "Screen Time access could not be requested. Please try again."
        case .authorizationConflict:
            return "Another app already manages Screen Time on this device."
        case .networkError:
            return "Network error. Check your connection and try again."
        case .authenticationMethodUnavailable:
            return "Set a device passcode first, then try again."
        case .unauthorized:   // iOS 26.4+
            return "FocusGuard isn't authorized to use Screen Time. Allow access and try again."
        @unknown default:
            return "Screen Time access could not be granted. Please try again."
        }
    }
}
