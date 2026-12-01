import XCTest

final class ShieldContentTests: XCTestCase {
    func testAppWithNameNamesIt() {
        let c = ShieldContent.make(for: .app(name: "Instagram"))
        XCTAssertEqual(c.title, "Instagram is blocked")
        XCTAssertEqual(c.subtitle, "FocusGuard is blocking this right now. Close it and get back to what matters.")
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

    func testLongAppNamesKeepTheirStart() {
        XCTAssertEqual(ShieldContent.make(for: .app(name: String(repeating: "b", count: 40))).title,
                       String(repeating: "b", count: 40) + " is blocked", "40 chars is kept whole")
        XCTAssertEqual(ShieldContent.make(for: .app(name: String(repeating: "b", count: 41))).title,
                       String(repeating: "b", count: 39) + "… is blocked", "41 chars is truncated")
    }

    func testTruncationNeverLeavesSpaceBeforeEllipsis() {
        let name = "A Very Long Application Name That Goes On Forever"   // char 39 is a space
        XCTAssertEqual(ShieldContent.make(for: .app(name: name)).title, "A Very Long Application Name That Goes… is blocked")
    }

    func testLongDomainsKeepTheSiteName() {
        let domain = "this-is-a-really-long-subdomain.example.com"        // 43 chars
        let title = ShieldContent.make(for: .website(domain: domain)).title
        XCTAssertEqual(title, "…-is-a-really-long-subdomain.example.com is blocked")   // last 39 chars
        XCTAssertTrue(title.contains("example.com"))
    }

    func testDomainTruncationDoesNotStartWithDot() {
        let domain = String(repeating: "a", count: 10) + "." + String(repeating: "b", count: 34) + ".com"
        let title = ShieldContent.make(for: .website(domain: domain)).title
        XCTAssertFalse(title.hasPrefix("…."), title)
    }

    func testNoUnlockOrSecondaryWording() {
        // Spec: Close only, no unlock in MVP.
        for target in [ShieldContent.Target.app(name: "X"), .website(domain: "x.com")] {
            let c = ShieldContent.make(for: target)
            XCTAssertFalse((c.title + c.subtitle + c.primaryButton).lowercased().contains("unlock"))
        }
    }
}
