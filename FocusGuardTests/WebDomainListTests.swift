import XCTest

final class WebDomainListTests: XCTestCase {
    private func host(_ input: String) -> String? { try? WebDomainList.normalize(input).get() }

    func testDefaultsMatchRequirement() {
        XCTAssertEqual(WebDomainList.defaults,
                       ["facebook.com", "instagram.com", "m.facebook.com", "fb.com", "l.instagram.com"])
        XCTAssertTrue(WebDomainList.defaults.allSatisfy { host($0) == $0 }, "defaults must already be normalized")
    }

    func testNormalizesUserInput() {
        XCTAssertEqual(host("  TikTok.com "), "tiktok.com")
        XCTAssertEqual(host("https://www.Reddit.com/r/all?x=1#top"), "www.reddit.com")
        XCTAssertEqual(host("http://x.com:8080/path"), "x.com")
        XCTAssertEqual(host("user:pw@news.ycombinator.com"), "news.ycombinator.com")
        XCTAssertEqual(host("youtube.com."), "youtube.com")
        XCTAssertEqual(host("sub-domain.example.co.uk"), "sub-domain.example.co.uk")
    }

    func testRejectsInvalidInput() {
        XCTAssertEqual(WebDomainList.normalize("   "), .failure(.empty))
        for bad in ["facebook", "face book.com", "-bad.com", "bad-.com", "a..com", ".com",
                    "example.c", "example.123", "exämple.com", "https://", String(repeating: "a", count: 64) + ".com"] {
            XCTAssertEqual(WebDomainList.normalize(bad), .failure(.invalid), bad)
        }
    }

    func testAddingRejectsDuplicateAfterNormalization() {
        XCTAssertEqual(WebDomainList.adding("HTTPS://Facebook.com/", to: ["facebook.com"]), .failure(.duplicate))
    }

    func testAddingAppends() {
        XCTAssertEqual(WebDomainList.adding("x.com", to: ["fb.com"]), .success(["fb.com", "x.com"]))
    }

    func testAddingEnforcesLimit() {
        let full = (1...WebDomainList.maxCount).map { "site\($0).com" }
        XCTAssertEqual(WebDomainList.adding("one-more.com", to: full), .failure(.limitReached))
        XCTAssertEqual(try WebDomainList.adding("last.com", to: Array(full.dropLast())).get().count, WebDomainList.maxCount)
    }

    func testLoadFallsBackToDefaultsOnlyWhenNeverSaved() {
        let suite = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = AppGroupStore(defaults: defaults)
        XCTAssertEqual(WebDomainList.load(from: store), WebDomainList.defaults)
        WebDomainList.save([], to: store)                       // user removed everything
        XCTAssertEqual(WebDomainList.load(from: store), [])
        defaults.set(Data("junk".utf8), forKey: AppGroupStore.Key.webDomains.rawValue)
        XCTAssertEqual(WebDomainList.load(from: store), WebDomainList.defaults, "corrupt → defaults")
    }
}
