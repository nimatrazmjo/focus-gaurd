import FamilyControls
import Foundation

/// Owns the user's FamilyActivityPicker selection (opaque app/category/web tokens) and
/// persists every change to the App Group so the extensions can decode it.
@MainActor
final class SelectionViewModel: ObservableObject {
    struct Counts: Equatable {
        var apps = 0
        var categories = 0
        var webDomains = 0
        var isEmpty: Bool { apps == 0 && categories == 0 && webDomains == 0 }
    }

    @Published var selection: FamilyActivitySelection {
        didSet {
            guard selection != oldValue else { return }
            store.write(selection, for: .selection)
            Log.app.info("selection saved apps=\(self.selection.applicationTokens.count) categories=\(self.selection.categoryTokens.count) web=\(self.selection.webDomainTokens.count)")
        }
    }
    @Published var isPickerPresented = false
    @Published private(set) var errorMessage: String?

    private let store: AppGroupStore
    /// Non-nil while blocks are locked (Block now lock or schedule window): nothing may be removed.
    private let lockedUntil: () -> Date?

    init(store: AppGroupStore, lockedUntil: @escaping () -> Date? = { nil }) {
        self.store = store
        self.lockedUntil = lockedUntil
        // Missing or undecodable (e.g. tokens from an older OS) → start empty; the user re-picks.
        self.selection = store.read(FamilyActivitySelection.self, for: .selection) ?? FamilyActivitySelection()
    }

    var counts: Counts {
        Counts(apps: selection.applicationTokens.count,
               categories: selection.categoryTokens.count,
               webDomains: selection.webDomainTokens.count)
    }

    var isLocked: Bool { lockedUntil() != nil }

    func presentPicker() { isPickerPresented = true }

    /// Picker writes go through here: while locked, additions are kept and removals are undone
    /// (old ∪ new), so one accidental untick never discards the session's additions (#21).
    func update(_ new: FamilyActivitySelection) {
        if let end = lockedUntil(), !Self.keepsEverything(of: selection, in: new) {
            errorMessage = "Can't remove apps or websites while blocking is locked. " + BlockNowViewModel.lockedMessage(until: end, calendar: .autoupdatingCurrent)
            selection = Self.merging(selection, into: new)
            objectWillChange.send()   // the picker binding re-reads the kept selection
            return
        }
        errorMessage = nil
        selection = new
    }

    /// `new` with every token of `old` it dropped put back.
    static func merging(_ old: FamilyActivitySelection, into new: FamilyActivitySelection) -> FamilyActivitySelection {
        var merged = new
        merged.applicationTokens.formUnion(old.applicationTokens)
        merged.categoryTokens.formUnion(old.categoryTokens)
        merged.webDomainTokens.formUnion(old.webDomainTokens)
        return merged
    }

    func clear() { update(FamilyActivitySelection()) }

    static func keepsEverything(of old: FamilyActivitySelection, in new: FamilyActivitySelection) -> Bool {
        new.applicationTokens.isSuperset(of: old.applicationTokens)
            && new.categoryTokens.isSuperset(of: old.categoryTokens)
            && new.webDomainTokens.isSuperset(of: old.webDomainTokens)
    }
}
