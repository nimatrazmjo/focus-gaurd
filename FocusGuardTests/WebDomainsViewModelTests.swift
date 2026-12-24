import XCTest

@MainActor
final class WebDomainsViewModelTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AppGroupStore!

    override func setUp() async throws {
        suiteName = "test.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        store = AppGroupStore(defaults: defaults)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testFreshInstallShowsDefaults() {
        let vm = WebDomainsViewModel(store: store)
        XCTAssertEqual(vm.domains, WebDomainList.defaults)
        XCTAssertTrue(vm.isDefaultList)
    }

    func testAddNormalizesPersistsAndClearsDraft() {
        let vm = WebDomainsViewModel(store: store)
        vm.draft = "https://TikTok.com/foryou"
        vm.add()
        XCTAssertEqual(vm.domains.last, "tiktok.com")
        XCTAssertEqual(vm.draft, "")
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isDefaultList)
        XCTAssertEqual(WebDomainsViewModel(store: store).domains.last, "tiktok.com", "survives relaunch")
    }

    func testInvalidInputKeepsDraftAndShowsError() {
        let vm = WebDomainsViewModel(store: store)
        vm.draft = "not a site"
        vm.add()
        XCTAssertEqual(vm.draft, "not a site")
        XCTAssertEqual(vm.errorMessage, WebDomainsViewModel.message(for: .invalid))
        XCTAssertEqual(vm.domains, WebDomainList.defaults)
    }

    func testDuplicateShowsError() {
        let vm = WebDomainsViewModel(store: store)
        vm.draft = "Facebook.com"
        vm.add()
        XCTAssertEqual(vm.errorMessage, WebDomainsViewModel.message(for: .duplicate))
    }

    func testSuccessfulAddClearsPreviousError() {
        let vm = WebDomainsViewModel(store: store)
        vm.draft = "nope"
        vm.add()
        vm.draft = "x.com"
        vm.add()
        XCTAssertNil(vm.errorMessage)
    }

    func testRemovePersists() {
        let vm = WebDomainsViewModel(store: store)
        vm.remove(atOffsets: IndexSet([0, 2]))       // facebook.com, m.facebook.com
        XCTAssertEqual(vm.domains, ["instagram.com", "fb.com", "l.instagram.com"])
        XCTAssertEqual(WebDomainsViewModel(store: store).domains, ["instagram.com", "fb.com", "l.instagram.com"])
    }

    func testRemovingEverythingStaysEmptyAcrossRelaunch() {
        let vm = WebDomainsViewModel(store: store)
        vm.remove(atOffsets: IndexSet(integersIn: 0..<vm.domains.count))
        XCTAssertEqual(WebDomainsViewModel(store: store).domains, [])
    }

    func testResetRestoresDefaults() {
        let vm = WebDomainsViewModel(store: store)
        vm.remove(atOffsets: IndexSet([0]))
        vm.draft = "bad"
        vm.add()
        vm.resetToDefaults()
        XCTAssertEqual(vm.domains, WebDomainList.defaults)
        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(WebDomainsViewModel(store: store).domains, WebDomainList.defaults)
    }

    func testCanAddIgnoresWhitespace() {
        let vm = WebDomainsViewModel(store: store)
        vm.draft = "   "
        XCTAssertFalse(vm.canAdd)
        vm.draft = "x"
        XCTAssertTrue(vm.canAdd)
    }

    func testEveryErrorHasADistinctMessage() {
        let messages = [WebDomainList.ValidationError.empty, .invalid, .duplicate, .limitReached]
            .map(WebDomainsViewModel.message(for:))
        XCTAssertFalse(messages.contains(where: \.isEmpty))
        XCTAssertEqual(Set(messages).count, 4)
        XCTAssertEqual(WebDomainsViewModel.message(for: .duplicate), "That website is already in the list.")
    }

    func testNewlineOnlyDraftCannotAddAndShowsNoError() {
        let vm = WebDomainsViewModel(store: store)
        vm.draft = "\n  \n"
        XCTAssertFalse(vm.canAdd)
        vm.add()                                     // Return pressed on an empty field
        XCTAssertNil(vm.errorMessage)
        XCTAssertEqual(vm.domains, WebDomainList.defaults)
    }

    // MARK: - F012 lock

    func testLockedRefusesRemovalButAllowsAdding() {
        let vm = WebDomainsViewModel(store: store, lockedUntil: { ScheduleTests.at(18, 0) })
        vm.remove(atOffsets: [0])
        XCTAssertEqual(vm.domains, WebDomainList.defaults)
        XCTAssertNotNil(vm.errorMessage)
        vm.draft = "tiktok.com"
        vm.add()
        XCTAssertEqual(vm.domains.last, "tiktok.com")
        vm.resetToDefaults()
        XCTAssertEqual(vm.domains.last, "tiktok.com", "reset that drops a site is refused")
        XCTAssertTrue(vm.isLocked)
    }

    func testRemovalAfterLockEndsClearsRefusal() {
        var locked: Date? = ScheduleTests.at(18, 0)
        let vm = WebDomainsViewModel(store: store, lockedUntil: { locked })
        vm.remove(atOffsets: [0])
        XCTAssertNotNil(vm.errorMessage)
        locked = nil
        vm.remove(atOffsets: [0])
        XCTAssertNil(vm.errorMessage)
    }

    func testLockedAllowsResetThatOnlyAddsBack() {
        var locked: Date? = nil
        let vm = WebDomainsViewModel(store: store, lockedUntil: { locked })
        vm.remove(atOffsets: [0])
        locked = ScheduleTests.at(18, 0)
        vm.resetToDefaults()
        XCTAssertEqual(vm.domains, WebDomainList.defaults)
    }
}
