import FamilyControls
import SwiftUI
import XCTest

/// Renders view states to PNG. ImageRenderer draws UIKit-backed containers (List,
/// NavigationStack, ProgressView) as placeholders, so list sections are rendered inside a VStack;
/// the List/NavigationStack wrapper itself is checked on device.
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

    private func render<V: View>(_ name: String, _ view: V, feature: String? = nil) throws {
        let renderer = ImageRenderer(content: view
            .frame(width: 393, height: 852)
            .background(Color(.systemBackground)))
        renderer.scale = 2
        let data = try XCTUnwrap(renderer.uiImage?.pngData(), "render failed: \(name)")
        var dir = outputDir!
        if let feature {
            dir = dir.deletingLastPathComponent().appendingPathComponent(feature)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        try data.write(to: dir.appendingPathComponent("\(name).png"))
    }

    func testRenderAppSelectionSection() throws {
        func section(_ c: SelectionViewModel.Counts) -> some View {
            VStack(alignment: .leading, spacing: 16) {
                AppSelectionSection(counts: c, onChoose: {}, onClear: {})
            }
            .padding(24)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-section-empty", section(.init()), feature: "F003")
        try render("02-section-two-apps", section(.init(apps: 2)), feature: "F003")
        try render("03-section-with-web", section(.init(apps: 2, categories: 1, webDomains: 3)), feature: "F003")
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

