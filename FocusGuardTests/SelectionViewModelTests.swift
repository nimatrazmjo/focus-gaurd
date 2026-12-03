import FamilyControls
import XCTest

/// Non-empty selections use `SelectionFixtures` (crafted opaque tokens). The real picker UI is
/// covered on device (BLOCKERS device checklist).
@MainActor
final class SelectionViewModelTests: XCTestCase {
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

    func testFreshInstallStartsEmpty() {
        let vm = SelectionViewModel(store: store)
        XCTAssertEqual(vm.selection, FamilyActivitySelection())
        XCTAssertTrue(vm.counts.isEmpty)
    }

    func testChangePersistsToAppGroup() {
        let vm = SelectionViewModel(store: store)
        vm.selection = FamilyActivitySelection(includeEntireCategory: true)
        let saved = store.read(FamilyActivitySelection.self, for: .selection)
        XCTAssertEqual(saved?.includeEntireCategory, true)
    }

    func testSelectionSurvivesRelaunch() {
        SelectionViewModel(store: store).selection = FamilyActivitySelection(includeEntireCategory: true)
        let relaunched = SelectionViewModel(store: store)
        XCTAssertEqual(relaunched.selection.includeEntireCategory, true)
    }

    func testSameValueDoesNotRewrite() {
        let vm = SelectionViewModel(store: store)
        XCTAssertNil(store.read(FamilyActivitySelection.self, for: .selection))
        vm.selection = FamilyActivitySelection()       // picker dismissed without changes
        XCTAssertNil(store.read(FamilyActivitySelection.self, for: .selection))
    }

    func testCorruptStoredSelectionFallsBackToEmpty() {
        defaults.set(Data("garbage".utf8), forKey: AppGroupStore.Key.selection.rawValue)
        let vm = SelectionViewModel(store: store)
        XCTAssertTrue(vm.counts.isEmpty)
    }

    func testClearResetsAndPersistsEmpty() {
        let vm = SelectionViewModel(store: store)
        vm.selection = FamilyActivitySelection(includeEntireCategory: true)
        vm.clear()
        XCTAssertEqual(vm.selection, FamilyActivitySelection())
        XCTAssertEqual(store.read(FamilyActivitySelection.self, for: .selection), FamilyActivitySelection())
    }

    func testPresentPickerSetsFlag() {
        let vm = SelectionViewModel(store: store)
        vm.presentPicker()
        XCTAssertTrue(vm.isPickerPresented)
    }

    func testCountsMapEachTokenKindToItsOwnField() throws {
        let vm = SelectionViewModel(store: store)
        vm.selection = try SelectionFixtures.selection(apps: 2, categories: 1, webDomains: 3)
        XCTAssertEqual(vm.counts, .init(apps: 2, categories: 1, webDomains: 3))
        XCTAssertFalse(vm.counts.isEmpty)
    }

    func testNonEmptySelectionPersistsAndSurvivesRelaunch() throws {
        let picked = try SelectionFixtures.selection(apps: 2, categories: 1)
        SelectionViewModel(store: store).selection = picked
        let relaunched = SelectionViewModel(store: store)
        XCTAssertEqual(relaunched.selection, picked)
        XCTAssertEqual(relaunched.counts, .init(apps: 2, categories: 1, webDomains: 0))
    }

    func testClearAfterNonEmptyPersistsEmpty() throws {
        let vm = SelectionViewModel(store: store)
        vm.selection = try SelectionFixtures.selection(apps: 2)
        vm.clear()
        XCTAssertTrue(SelectionViewModel(store: store).counts.isEmpty)
    }

    func testCountsEmptyLogic() {
        XCTAssertTrue(SelectionViewModel.Counts().isEmpty)
        XCTAssertFalse(SelectionViewModel.Counts(apps: 1).isEmpty)
        XCTAssertFalse(SelectionViewModel.Counts(categories: 1).isEmpty)
        XCTAssertFalse(SelectionViewModel.Counts(webDomains: 1).isEmpty)
    }

    // MARK: - F012 lock

    func testLockedRefusesRemovalButAllowsAdding() throws {
        let one = try SelectionFixtures.selection(apps: 1)
        let two = try SelectionFixtures.selection(apps: 2)   // same first token + one more
        var locked: Date? = nil
        let vm = SelectionViewModel(store: store, lockedUntil: { locked })
        vm.update(one)
        locked = ScheduleTests.at(18, 0)
        vm.update(two)
        XCTAssertEqual(vm.selection, two, "adding is allowed")
        XCTAssertNil(vm.errorMessage)
        vm.update(one)
        XCTAssertEqual(vm.selection, two, "removal refused")
        XCTAssertNotNil(vm.errorMessage)
        vm.clear()
        XCTAssertEqual(vm.selection, two, "clear refused")
        XCTAssertEqual(store.read(FamilyActivitySelection.self, for: .selection), two)
        XCTAssertTrue(vm.isLocked)
    }

    /// #21: one session that adds and removes keeps the additions; only removals are undone.
    func testLockedSessionWithRemovalKeepsAdditions() throws {
        let old = try SelectionFixtures.selection(apps: 2)                 // apps 1, 2
        let new = try SelectionFixtures.selection(apps: 1, categories: 1)  // app 1 kept, app 2 dropped, category added
        var locked: Date? = nil
        let vm = SelectionViewModel(store: store, lockedUntil: { locked })
        vm.update(old)
        locked = ScheduleTests.at(18, 0)
        vm.update(new)
        XCTAssertEqual(vm.selection.applicationTokens, old.applicationTokens, "dropped app restored")
        XCTAssertEqual(vm.selection.categoryTokens, new.categoryTokens, "added category kept")
        XCTAssertNotNil(vm.errorMessage, "removal still reported")
        XCTAssertEqual(store.read(FamilyActivitySelection.self, for: .selection), vm.selection, "merge persisted")
    }

    func testUnlockedAllowsRemoval() throws {
        let vm = SelectionViewModel(store: store, lockedUntil: { nil })
        vm.update(try SelectionFixtures.selection(apps: 2))
        vm.clear()
        XCTAssertTrue(vm.counts.isEmpty)
        XCTAssertFalse(vm.isLocked)
    }
}
