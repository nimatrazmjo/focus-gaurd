import XCTest

/// Host and extension must agree on these strings (cross-process contract).
final class UsageReportContextIDTests: XCTestCase {
    func testIDsAreUniqueAndStable() {
        XCTAssertEqual(Set(UsageReportContextID.all).count, UsageReportContextID.all.count)
        XCTAssertEqual(UsageReportContextID.weekComparison, "weekComparison")
        XCTAssertEqual(UsageReportContextID.todayHourly, "todayHourly")
        XCTAssertEqual(UsageReportContextID.topApps, "topApps")
    }
}
