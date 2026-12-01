import FamilyControls
import XCTest

/// ApplicationToken etc. are opaque and can't be minted in tests, so non-empty selections are
/// covered on device (BLOCKERS device checklist). These cover load/persist/corruption paths.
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

    func testCountsEmptyLogic() {
        XCTAssertTrue(SelectionViewModel.Counts().isEmpty)
        XCTAssertFalse(SelectionViewModel.Counts(apps: 1).isEmpty)
        XCTAssertFalse(SelectionViewModel.Counts(categories: 1).isEmpty)
        XCTAssertFalse(SelectionViewModel.Counts(webDomains: 1).isEmpty)
        XCTAssertEqual(SelectionViewModel.counts(for: FamilyActivitySelection()), .init())
    }
}
