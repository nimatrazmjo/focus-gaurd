import Combine
import FamilyControls

/// Seam over `AuthorizationCenter` so the view model is testable in the simulator.
@MainActor
protocol AuthorizationClient {
    var status: AuthorizationStatus { get }
    var statusPublisher: AnyPublisher<AuthorizationStatus, Never> { get }
    func requestIndividualAuthorization() async throws
}

@MainActor
struct SystemAuthorizationClient: AuthorizationClient {
    var status: AuthorizationStatus { AuthorizationCenter.shared.authorizationStatus }

    var statusPublisher: AnyPublisher<AuthorizationStatus, Never> {
        AuthorizationCenter.shared.$authorizationStatus.eraseToAnyPublisher()
    }

    func requestIndividualAuthorization() async throws {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }
}
