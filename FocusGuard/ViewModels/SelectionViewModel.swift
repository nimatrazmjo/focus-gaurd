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

    private let store: AppGroupStore

    init(store: AppGroupStore) {
        self.store = store
        // Missing or undecodable (e.g. tokens from an older OS) → start empty; the user re-picks.
        self.selection = store.read(FamilyActivitySelection.self, for: .selection) ?? FamilyActivitySelection()
    }

    var counts: Counts { Self.counts(for: selection) }

    static func counts(for selection: FamilyActivitySelection) -> Counts {
        Counts(apps: selection.applicationTokens.count,
               categories: selection.categoryTokens.count,
               webDomains: selection.webDomainTokens.count)
    }

    func presentPicker() { isPickerPresented = true }

    func clear() { selection = FamilyActivitySelection() }
}
