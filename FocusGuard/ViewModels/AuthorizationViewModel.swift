import Combine
import FamilyControls
import Foundation

/// Drives onboarding: requests `.individual` Screen Time authorization and tracks
/// approved / denied / revoked. "Revoked" = was approved before, not approved now.
@MainActor
final class AuthorizationViewModel: ObservableObject {
    enum State: Equatable {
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

    init(client: AuthorizationClient, store: AppGroupStore) {
        self.client = client
        self.store = store
        self.state = Self.map(client.status)
        recordApprovalIfNeeded()
        cancellable = client.statusPublisher
            .removeDuplicates()
            .sink { [weak self] status in self?.apply(status) }
    }

    /// Approved earlier (persisted in the App Group) but not approved now.
    var isRevoked: Bool {
        state != .approved && (store.read(Bool.self, for: .hadAuthorization) ?? false)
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
        apply(client.status)
    }

    /// Re-read status, e.g. when returning to the foreground after changing Settings.
    func refresh() {
        apply(client.status)
    }

    private func apply(_ status: AuthorizationStatus) {
        let newState = Self.map(status)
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
        // iOS 26.4 adds `.approvedWithDataAccess`; any approved flavour counts as approved.
        if #available(iOS 26.4, *), status == .approvedWithDataAccess { return .approved }
        switch status {
        case .approved: return .approved
        case .denied: return .denied
        case .notDetermined: return .notDetermined
        default: return .notDetermined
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
        case .authorizationConflict:
            return "Another app already manages Screen Time on this device."
        case .networkError:
            return "Network error. Check your connection and try again."
        case .authenticationMethodUnavailable:
            return "Set a device passcode first, then try again."
        default:
            return "Screen Time access could not be granted. Please try again."
        }
    }
}
