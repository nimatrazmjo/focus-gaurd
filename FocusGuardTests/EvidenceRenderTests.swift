import FamilyControls
import SwiftUI
import XCTest

/// Renders view states to PNG. ImageRenderer draws UIKit-backed containers (List,
/// NavigationStack, ProgressView) as placeholders, so list sections are rendered inside a VStack;
/// the List/NavigationStack wrapper itself is checked on device.
/// Each test writes only to `<evidence root>/<FID>/`. Opt-in (writes into the repo):
/// `./scripts/render-evidence.sh`. Skipped during the normal verify.
@MainActor
final class EvidenceRenderTests: XCTestCase {
    private var evidenceRoot: URL!

    override func setUpWithError() throws {
        guard let dir = ProcessInfo.processInfo.environment["RENDER_EVIDENCE_DIR"] else {
            throw XCTSkip("set TEST_RUNNER_RENDER_EVIDENCE_DIR to render evidence")
        }
        evidenceRoot = URL(fileURLWithPath: dir)
    }

    private func render<V: View>(_ name: String, _ view: V, feature: String) throws {
        let renderer = ImageRenderer(content: view
            .frame(width: 393, height: 852)
            .background(Color(.systemBackground)))
        renderer.scale = 2
        let data = try XCTUnwrap(renderer.uiImage?.pngData(), "render failed: \(name)")
        let dir = evidenceRoot.appendingPathComponent(feature)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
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

    func testRenderWebDomainsSection() throws {
        func section(_ domains: [String], draft: String = "", error: String? = nil) -> some View {
            VStack(alignment: .leading, spacing: 16) {
                WebDomainsSection(domains: domains, draft: .constant(draft), errorMessage: error,
                                  canAdd: !draft.isEmpty, isDefaultList: domains == WebDomainList.defaults,
                                  onAdd: {}, onDelete: { _ in }, onReset: {})
            }
            .padding(24)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-defaults", section(WebDomainList.defaults), feature: "F004")
        try render("02-invalid-input", section(WebDomainList.defaults, draft: "not a site",
                   error: WebDomainsViewModel.message(for: .invalid)), feature: "F004")
        try render("03-edited", section(["instagram.com", "fb.com", "tiktok.com"]), feature: "F004")
        try render("04-empty", section([]), feature: "F004")
    }

    func testRenderBlockNowSection() throws {
        func section(_ on: Bool, error: String? = nil) -> some View {
            VStack(alignment: .leading, spacing: 16) {
                BlockNowSection(isBlocking: on, lockedUntilText: nil, errorMessage: error,
                                endText: { _, _ in "" }, onStart: { _ in }, onStop: {})
            }
            .padding(24)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-off", section(false), feature: "F005")
        try render("02-on", section(true), feature: "F005")
        try render("03-nothing-to-block", section(false, error: BlockNowViewModel.nothingToBlockMessage), feature: "F005")
    }

    func testRenderCommitmentLock() throws {
        let end = "Dec 2, 2026 at 12:00 PM"
        try render("01-block-now-off", VStack(alignment: .leading) {
            BlockNowSection(isBlocking: false, lockedUntilText: nil, errorMessage: nil,
                            endText: { _, _ in end }, onStart: { _ in }, onStop: {})
        }.padding(24).frame(maxHeight: .infinity, alignment: .top), feature: "F012")
        try render("02-block-now-locked", VStack(alignment: .leading) {
            BlockNowSection(isBlocking: true, lockedUntilText: end, errorMessage: nil,
                            endText: { _, _ in end }, onStart: { _ in }, onStop: {})
        }.padding(24).frame(maxHeight: .infinity, alignment: .top), feature: "F012")
        // The duration sheet (NavigationStack + Form) renders as a placeholder here; checked on device.
        try render("04-apps-locked", VStack(alignment: .leading) {
            AppSelectionSection(counts: .init(apps: 2), isLocked: true,
                                errorMessage: "Can't remove apps or websites while blocking is locked. Locked until \(end).",
                                onChoose: {}, onClear: {})
        }.padding(24).frame(maxHeight: .infinity, alignment: .top), feature: "F012")
    }

    func testRenderScheduleSection() throws {
        func section(enabled: Bool, summary: String, changes: Bool, error: String? = nil) -> some View {
            VStack(alignment: .leading, spacing: 16) {
                ScheduleSection(isEnabled: .constant(enabled), start: .constant(Date()), end: .constant(Date()),
                                summary: summary, hasChanges: changes, errorMessage: error, onSave: {})
            }
            .padding(24)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-off", section(enabled: false, summary: "No schedule is active.", changes: false), feature: "F006")
        try render("02-saved-overnight", section(enabled: true,
            summary: "Blocks every day 10:00 PM – 7:00 AM (overnight).", changes: false), feature: "F006")
        try render("03-too-short", section(enabled: true, summary: "No schedule is active. Unsaved changes.", changes: true,
            error: ScheduleViewModel.message(for: Schedule.ValidationError.tooShort)), feature: "F006")
    }

    func testRenderStatusSection() throws {
        let nineToFive = Schedule(startMinutes: 9 * 60, endMinutes: 17 * 60, isEnabled: true)
        func section(manual: Bool = false, targets: Bool = true, _ schedule: Schedule, at hour: Int) -> some View {
            VStack(alignment: .leading, spacing: 16) {
                StatusSection(status: BlockStatus(manualBlock: manual, hasTargets: targets, schedule: schedule,
                                                  now: ScheduleTests.at(hour, 0), calendar: ScheduleTests.utc))
            }
            .padding(24)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-idle-no-schedule", section(.default, at: 12), feature: "F009")
        try render("02-before-window", section(nineToFive, at: 8), feature: "F009")
        try render("03-scheduled-block", section(nineToFive, at: 12), feature: "F009")
        try render("04-block-now", section(manual: true, nineToFive, at: 20), feature: "F009")
        try render("05-window-nothing-selected", section(targets: false, nineToFive, at: 12), feature: "F009")
    }

    func testRenderOnboardingStates() throws {
        // `.checking` (ProgressView) is not rendered: ImageRenderer draws ProgressView as an
        // "unsupported view" placeholder. Its behaviour is covered by AuthorizationViewModelTests.
        try render("01-onboarding", OnboardingView(isRevoked: false, isRequesting: false, errorMessage: nil, onContinue: {}), feature: "F002")
        try render("02-onboarding-error", OnboardingView(isRevoked: false, isRequesting: false,
            errorMessage: AuthorizationViewModel.message(for: FamilyControlsError.authenticationMethodUnavailable), onContinue: {}), feature: "F002")
        try render("03-onboarding-revoked", OnboardingView(isRevoked: true, isRequesting: false, errorMessage: nil, onContinue: {}), feature: "F002")
        try render("04-denied", AccessDeniedView(isRevoked: false, isRequesting: false, errorMessage: nil, onRetry: {}), feature: "F002")
        try render("05-denied-revoked", AccessDeniedView(isRevoked: true, isRequesting: false, errorMessage: nil, onRetry: {}), feature: "F002")
    }

    // MARK: usage (Phase 08) — the real report is blank in the simulator; fixtures stand in.

    /// Thursday 2026-12-17 14:00 UTC; last week 4 h/day, this week 3 h/day, today `today` h so far.
    static func usageFixture(lastWeek: [Double]? = Array(repeating: 4, count: 7),
                             thisWeek: [Double] = [3, 3, 3, 1], nowDay: Int = 17, nowHour: Int = 14) -> UsageComparison {
        let c = UsageWindowTests.calendar()
        func sample(_ day: Int, _ hours: Double) -> UsageSample {
            let start = UsageWindowTests.date(c, 2026, 12, day)
            return UsageSample(interval: DateInterval(start: start, end: c.date(byAdding: .day, value: 1, to: start)!),
                               duration: hours * 3600)
        }
        // A negative value means "no data that day" (no sample).
        let last = (lastWeek ?? []).enumerated().filter { $0.element >= 0 }.map { sample(7 + $0.offset, $0.element) }
        let this = thisWeek.enumerated().map { sample(14 + $0.offset, $0.element) }
        return UsageComparison(samples: last + this, now: UsageWindowTests.date(c, 2026, 12, nowDay, nowHour), calendar: c)
    }

    func testRenderUsageScreenF014() throws {
        func report(_ u: UsageComparison) -> some View {
            WeekComparisonView(comparison: u).frame(height: 500).padding(24)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-home-row", VStack(alignment: .leading) { UsageSection(report: AnyView(EmptyView())) }
            .padding(24).frame(maxHeight: .infinity, alignment: .top), feature: "F014")
        try render("02-report-summary", report(Self.usageFixture()), feature: "F014")
        try render("03-report-empty", report(Self.usageFixture(lastWeek: nil, thisWeek: [])), feature: "F014")
        // The tab picker and spinner draw as placeholders in ImageRenderer; the report stands in with the fixture.
        try render("04-usage-screen", UsagePanel(report: AnyView(WeekComparisonView(comparison: Self.usageFixture()).frame(height: 500))).padding(24).frame(maxHeight: .infinity, alignment: .top),
                   feature: "F014")
    }

    func testRenderWeekChartF015() throws {
        func report(_ u: UsageComparison) -> some View {
            WeekComparisonView(comparison: u).frame(height: 500).padding(24)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-full-week", report(Self.usageFixture(lastWeek: [4, 5, 3.5, 4, 6, 7, 5],
                                                            thisWeek: [3, 4.2, 2.5, 3, 3.5, 5, 1.2], nowDay: 20, nowHour: 18)),
                   feature: "F015")
        try render("02-partial-week", report(Self.usageFixture()), feature: "F015")
        try render("03-first-day", report(Self.usageFixture(thisWeek: [0.75], nowDay: 14, nowHour: 11)), feature: "F015")
        try render("04-no-last-week", report(Self.usageFixture(lastWeek: nil, thisWeek: [2, 1.5, 3, 0.5])), feature: "F015")
        try render("05-heavy", report(Self.usageFixture(lastWeek: [13, 14, 12, 15, 16, 11, 13], thisWeek: [14, 15.5, 13, 6])),
                   feature: "F015")
        try render("06-light-minutes", report(Self.usageFixture(lastWeek: [0.3, 0.2, 0.4, 0.25, 0.1, 0.5, 0.2],
                                                                thisWeek: [0.2, 0.1, 0.35, 0.05])), feature: "F015")
        try render("07-empty", report(Self.usageFixture(lastWeek: nil, thisWeek: [])), feature: "F015")
        try render("09-accessibility-size", WeekComparisonView(comparison: Self.usageFixture()).frame(height: 800).padding(24)
            .environment(\.dynamicTypeSize, .accessibility3), feature: "F015")
        try render("10-dark", report(Self.usageFixture()).environment(\.colorScheme, .dark), feature: "F015")
        try render("08-partial-last-week", report(Self.usageFixture(lastWeek: [-1, -1, 3],
                                                                    thisWeek: [2, 4, 9, 0.5])), feature: "F015")
    }

    /// Thursday 2026-12-17, now = `hour`:30 UTC; minutes per hour from 00:00.
    static func hoursFixture(_ minutes: [Double], hour: Int = 14) -> UsageHours {
        let c = UsageWindowTests.calendar()
        let samples = minutes.enumerated().map { h, m in
            UsageSample(interval: DateInterval(start: UsageWindowTests.date(c, 2026, 12, 17, h), duration: 3600), duration: m * 60)
        }
        return UsageHours(samples: samples, now: UsageWindowTests.date(c, 2026, 12, 17, hour, 30), calendar: c)
    }

    func testRenderTodayHourlyF016() throws {
        func report(_ u: UsageHours) -> some View {
            TodayHourlyView(hours: u).frame(height: 500).padding(24).frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-today", report(Self.hoursFixture([0, 0, 0, 0, 0, 0, 0, 12, 35, 20, 5, 8, 42, 15, 10])), feature: "F016")
        try render("02-late-evening", report(Self.hoursFixture([2, 0, 0, 0, 0, 0, 5, 20, 30, 10, 0, 15, 25, 18, 9, 6, 22, 40, 55, 60, 48, 35, 20],
                                                               hour: 22)), feature: "F016")
        try render("03-early-morning", report(Self.hoursFixture([4, 0, 0, 0, 0, 0, 0, 3], hour: 7)), feature: "F016")
        try render("04-empty", report(Self.hoursFixture([])), feature: "F016")
        try render("05-accessibility-size", report(Self.hoursFixture([0, 0, 0, 0, 0, 0, 0, 12, 35, 20, 5, 8, 42, 15, 10]))
            .environment(\.dynamicTypeSize, .accessibility3), feature: "F016")
    }

    func testRenderTopAppsF017() throws {
        let c = UsageWindowTests.calendar()
        func s(_ key: String, _ day: Int, _ hours: Double) -> (key: String, sample: UsageSample) {
            let start = UsageWindowTests.date(c, 2026, 12, day)
            return (key, UsageSample(interval: DateInterval(start: start, duration: 86_400), duration: hours * 3600))
        }
        let now = UsageWindowTests.date(c, 2026, 12, 17, 14)
        func report(_ samples: [(key: String, sample: UsageSample)]) -> some View {
            TopAppsView(top: TopUsage(samples: samples, now: now, calendar: c)) { name in
                Label(name, systemImage: "app.fill")
            }
            .frame(height: 600).padding(24).frame(maxHeight: .infinity, alignment: .top)
        }
        try render("01-top-five", report([s("Instagram", 14, 2), s("Instagram", 15, 1.5), s("Instagram", 7, 3),
                                          s("Instagram", 8, 2), s("YouTube", 16, 3), s("YouTube", 9, 2.5),
                                          s("Safari", 15, 1), s("Safari", 8, 1), s("Messages", 14, 0.4),
                                          s("Facebook", 17, 0.2), s("Facebook", 7, 1.5), s("Maps", 14, 0.1)]), feature: "F017")
        try render("02-new-this-week", report([s("Duolingo", 15, 0.5), s("Notes", 16, 0.25)]), feature: "F017")
        try render("03-empty", report([s("Instagram", 9, 2)]), feature: "F017")
        try render("04-accessibility-size", report([s("Instagram", 14, 2), s("Instagram", 7, 3), s("Facebook", 17, 0.2), s("Facebook", 7, 1.5)])
            .environment(\.dynamicTypeSize, .accessibility3), feature: "F017")
    }
}
