import XCTest

final class UsageFormatTests: XCTestCase {
    func testDuration() {
        XCTAssertEqual(UsageFormat.duration(0), "0m")
        XCTAssertEqual(UsageFormat.duration(-5), "0m")
        XCTAssertEqual(UsageFormat.duration(59), "<1m")
        XCTAssertEqual(UsageFormat.duration(60), "1m")
        XCTAssertEqual(UsageFormat.duration(45 * 60 + 59), "45m", "rounds down")
        XCTAssertEqual(UsageFormat.duration(3600), "1h")
        XCTAssertEqual(UsageFormat.duration(3 * 3600 + 12 * 60), "3h 12m")
        XCTAssertEqual(UsageFormat.duration(23 * 3600 + 59 * 60), "23h 59m")
    }

    func testDelta() {
        XCTAssertEqual(UsageFormat.delta(nil), "—")
        XCTAssertEqual(UsageFormat.delta(.infinity), "—")
        XCTAssertEqual(UsageFormat.delta(0.12), "↑12%")
        XCTAssertEqual(UsageFormat.delta(-0.08), "↓8%")
        XCTAssertEqual(UsageFormat.delta(0.001), "0%")
        XCTAssertEqual(UsageFormat.delta(-0.125), "↓13%")
        XCTAssertEqual(UsageFormat.delta(2), "↑200%")
    }

    func testReportContextIDsAreUniqueAndStable() {
        XCTAssertEqual(Set(UsageReportContextID.all).count, UsageReportContextID.all.count)
        XCTAssertEqual(UsageReportContextID.weekComparison, "weekComparison")
    }
}
