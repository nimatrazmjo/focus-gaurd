import SwiftUI
import UIKit
import XCTest

/// Nothing can scroll inside a report on Home, so its content must fit the row at every text size.
@MainActor
final class UsageReportPageTests: XCTestCase {
    private let sizes: [(DynamicTypeSize, UIContentSizeCategory)] = [
        (.large, .large), (.xLarge, .extraLarge), (.xxLarge, .extraExtraLarge), (.xxxLarge, .extraExtraExtraLarge),
        (.accessibility1, .accessibilityMedium), (.accessibility2, .accessibilityLarge),
        (.accessibility3, .accessibilityExtraLarge), (.accessibility4, .accessibilityExtraExtraLarge),
        (.accessibility5, .accessibilityExtraExtraExtraLarge)]

    private func assertFits<V: View>(_ page: UsageReportPage, _ view: V, file: StaticString = #filePath, line: UInt = #line) {
        for width: CGFloat in [256, 303, 313, 361] {   // row widths, iPhone SE to Pro Max
            for (type, category) in sizes {
                let host = UIHostingController(rootView: view.fixedSize(horizontal: false, vertical: true)
                    .frame(width: width).environment(\.dynamicTypeSize, type))
                let needed = host.sizeThatFits(in: CGSize(width: width, height: 10_000)).height
                let scale = UIFontMetrics(forTextStyle: .body)
                    .scaledValue(for: 100, compatibleWith: UITraitCollection(preferredContentSizeCategory: category)) / 100
                let given = page.height(textScale: scale, isAccessibilitySize: type.isAccessibilitySize)
                XCTAssertGreaterThan(needed, 100, "measured nothing", file: file, line: line)
                XCTAssertLessThanOrEqual(needed, given, "\(page) \(type) width \(width)", file: file, line: line)
            }
        }
    }

    func testWeekFits() {
        assertFits(.week, WeekComparisonView(comparison: EvidenceRenderTests.usageFixture()))
        assertFits(.week, WeekComparisonView(comparison: EvidenceRenderTests.usageFixture(lastWeek: [-1, -1, 3], thisWeek: [2, 4, 9, 0.5])))
    }

    func testTodayFits() {
        assertFits(.today, TodayHourlyView(hours: EvidenceRenderTests.hoursFixture([0, 0, 0, 0, 0, 0, 0, 12, 35, 20, 5, 8, 42, 15, 10])))
    }

    func testTopFiveAppsFit() {
        assertFits(.apps, TopAppsView(top: EvidenceRenderTests.topFiveFixture()) { Label($0, systemImage: "app.fill") })
        // Late in a heavy week: five long names, every line at its longest.
        let names = ["Instagram Threads", "YouTube Music", "Google Calendar", "Microsoft Outlook", "Facebook Messenger"]
        let heavy = names.flatMap { [EvidenceRenderTests.appSample($0, 14, 12.8), EvidenceRenderTests.appSample($0, 15, 10.65),
                                     EvidenceRenderTests.appSample($0, 7, 10.8)] }
        assertFits(.apps, TopAppsView(top: EvidenceRenderTests.topFixture(heavy)) { Label($0, systemImage: "app.fill") })
    }
}
