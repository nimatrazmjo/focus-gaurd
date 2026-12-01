import FamilyControls
import SwiftUI
import XCTest

/// Renders each onboarding state to PNG. Only plain SwiftUI renders: ImageRenderer draws
/// UIKit-backed views (List, NavigationStack, ProgressView) as placeholders, and this host-less
/// bundle has no window scene for snapshots — those screens go on the device checklist.
/// Output goes to `.harness/evidence/`. Opt-in (writes into the repo):
/// `./scripts/render-evidence.sh`. Skipped during the normal verify.
@MainActor
final class EvidenceRenderTests: XCTestCase {
    private var outputDir: URL!

    override func setUpWithError() throws {
        guard let dir = ProcessInfo.processInfo.environment["RENDER_EVIDENCE_DIR"] else {
            throw XCTSkip("set TEST_RUNNER_RENDER_EVIDENCE_DIR to render evidence")
        }
        outputDir = URL(fileURLWithPath: dir)
        try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)
    }

    private func render<V: View>(_ name: String, _ view: V) throws {
        let renderer = ImageRenderer(content: view
            .frame(width: 393, height: 852)
            .background(Color(.systemBackground)))
        renderer.scale = 2
        let data = try XCTUnwrap(renderer.uiImage?.pngData(), "render failed: \(name)")
        try data.write(to: outputDir.appendingPathComponent("\(name).png"))
    }

    func testRenderOnboardingStates() throws {
        // `.checking` (ProgressView) is not rendered: ImageRenderer draws ProgressView as an
        // "unsupported view" placeholder. Its behaviour is covered by AuthorizationViewModelTests.
        try render("01-onboarding", OnboardingView(isRevoked: false, isRequesting: false, errorMessage: nil, onContinue: {}))
        try render("02-onboarding-error", OnboardingView(isRevoked: false, isRequesting: false,
            errorMessage: AuthorizationViewModel.message(for: FamilyControlsError.authenticationMethodUnavailable), onContinue: {}))
        try render("03-onboarding-revoked", OnboardingView(isRevoked: true, isRequesting: false, errorMessage: nil, onContinue: {}))
        try render("04-denied", AccessDeniedView(isRevoked: false, isRequesting: false, errorMessage: nil, onRetry: {}))
        try render("05-denied-revoked", AccessDeniedView(isRevoked: true, isRequesting: false, errorMessage: nil, onRetry: {}))
    }
}

