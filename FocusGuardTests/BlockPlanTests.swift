import FamilyControls
import XCTest

final class BlockPlanTests: XCTestCase {
    func testMapsEveryTargetKindToItsOwnSet() throws {
        let selection = try SelectionFixtures.selection(apps: 2, categories: 1, webDomains: 3)
        let plan = BlockPlan(selection: selection, webDomains: ["facebook.com", "instagram.com"])
        XCTAssertEqual(plan.applications, selection.applicationTokens)
        XCTAssertEqual(plan.categories, selection.categoryTokens)
        XCTAssertEqual(plan.webDomainTokens, selection.webDomainTokens)
        XCTAssertEqual(plan.filteredDomains, ["facebook.com", "instagram.com"])
        XCTAssertEqual(plan.applications.count, 2)
        XCTAssertEqual(plan.categories.count, 1)
        XCTAssertEqual(plan.webDomainTokens.count, 3)
        XCTAssertFalse(plan.isEmpty)
    }

    func testEmptyOnlyWhenNothingAtAll() throws {
        XCTAssertTrue(BlockPlan(selection: FamilyActivitySelection(), webDomains: []).isEmpty)
        XCTAssertFalse(BlockPlan(selection: FamilyActivitySelection(), webDomains: ["fb.com"]).isEmpty, "web-only is valid")
        XCTAssertFalse(BlockPlan(selection: try SelectionFixtures.selection(apps: 1), webDomains: []).isEmpty, "apps-only is valid")
        XCTAssertFalse(BlockPlan(selection: try SelectionFixtures.selection(categories: 1), webDomains: []).isEmpty)
        XCTAssertFalse(BlockPlan(selection: try SelectionFixtures.selection(webDomains: 1), webDomains: []).isEmpty)
    }

    func testDefaultWebListBecomesFilterSet() {
        let plan = BlockPlan(selection: FamilyActivitySelection(), webDomains: WebDomainList.defaults)
        XCTAssertEqual(plan.filteredDomains, Set(WebDomainList.defaults))
    }
}
