import XCTest

final class ShieldContentTests: XCTestCase {
    func testAppWithNameNamesIt() {
        let c = ShieldContent.make(for: .app(name: "Instagram"))
        XCTAssertEqual(c.title, "Instagram is blocked")
        XCTAssertEqual(c.subtitle, ShieldContent.subtitleText)
        XCTAssertEqual(c.primaryButton, "Close")
        XCTAssertEqual(c.iconSystemName, "shield.lefthalf.filled")
    }

    func testWebsiteNamesDomain() {
        XCTAssertEqual(ShieldContent.make(for: .website(domain: "facebook.com")).title, "facebook.com is blocked")
    }

    func testMissingOrBlankNamesFallBack() {
        XCTAssertEqual(ShieldContent.make(for: .app(name: nil)).title, "This app is blocked")
        XCTAssertEqual(ShieldContent.make(for: .app(name: "  \n")).title, "This app is blocked")
        XCTAssertEqual(ShieldContent.make(for: .website(domain: nil)).title, "This website is blocked")
        XCTAssertEqual(ShieldContent.make(for: .website(domain: "")).title, "This website is blocked")
    }

    func testNamesAreTrimmed() {
        XCTAssertEqual(ShieldContent.make(for: .app(name: "  Facebook ")).title, "Facebook is blocked")
    }

    func testVeryLongNamesAreTruncated() {
        let title = ShieldContent.make(for: .website(domain: String(repeating: "a", count: 100) + ".com")).title
        XCTAssertEqual(title, String(repeating: "a", count: 39) + "… is blocked")
        XCTAssertEqual(ShieldContent.make(for: .app(name: String(repeating: "b", count: 40))).title,
                       String(repeating: "b", count: 40) + " is blocked", "40 chars is kept whole")
    }

    func testNoUnlockOrSecondaryWording() {
        // Spec: Close only, no unlock in MVP.
        for target in [ShieldContent.Target.app(name: "X"), .website(domain: "x.com")] {
            let c = ShieldContent.make(for: target)
            XCTAssertFalse((c.title + c.subtitle + c.primaryButton).lowercased().contains("unlock"))
        }
    }
}
