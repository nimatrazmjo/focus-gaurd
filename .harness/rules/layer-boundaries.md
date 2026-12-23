# Layer Boundaries

The enforceable rules behind `architecture/ARCHITECTURE.md`. `scripts/SCRIPTS.md` →
check-architecture validates these; a violation fails the build and blocks "done." These are
import-direction rules — dependencies point one way only.

> **Deferred until you have the requirement.** While this file has no real rules,
> check-architecture is a permissive no-op (it exits 0), so the loop runs from feature one with
> no architecture defined. The moment you write real rules below, it becomes an enforcing gate.
> Boundaries differ by project type — a full-stack app, a DevOps/IaC repo, and an Airflow
> pipeline each guard different things; `architecture/ARCHETYPES.md` sketches all three. Fill
> from the closest one.

## Allowed dependency direction

    FocusGuard/Views -> FocusGuard/ViewModels -> Shared -> Apple frameworks
    FocusGuard/Reports (report host, injected into Views by the composition root) -> Shared
    <Extension>/      -> Shared -> Apple frameworks
    Shared            -> Foundation, FamilyControls, ManagedSettings, DeviceActivity, os (nothing else)

## The rules (each must be checkable)

1. `Shared/**/*.swift` imports only: Foundation, FamilyControls, ManagedSettings, DeviceActivity, os.
   No SwiftUI/UIKit/ManagedSettingsUI.
2. Extension dirs never import SwiftUI (memory limits), except `UsageReportExtension/`, which
   must (a `DeviceActivityReportScene`'s content is a SwiftUI view hosted by ExtensionKit).
   `UsageReportExtension/` imports only Foundation, SwiftUI, Charts, DeviceActivity, ExtensionKit,
   FamilyControls, ManagedSettings, os. Only `ShieldConfigurationExtension/` may import UIKit /
   ManagedSettingsUI.
3. `project.yml`: extension targets' sources are only their own dir + `Shared`; never `FocusGuard`.
4. `FocusGuard/Views/**` never imports ManagedSettings or DeviceActivity (side effects go through
   ViewModels → Shared). FamilyControls allowed (FamilyActivityPicker). `FocusGuard/Reports/**`
   may import SwiftUI + DeviceActivity (only to build `DeviceActivityReport` + its filter) and
   never ManagedSettings, `AppGroupStore` or `BlockManager`; Views get the report as an injected view.
5. No singletons: `static let shared` appears only in `Shared/AppGroupStore.swift`.
6. The App Group id string `group.com.nimat.focusguard` appears in non-test Swift only in
   `Shared/AppGroupStore.swift` (`FocusGuardTests/` may assert it).
7. `UsageReportExtension/**` never references `AppGroupStore`, `UserDefaults`, `URLSession` or
   `FileManager` (usage data must not leave the report process), and its entitlements carry no
   App Group. `Charts` is imported only in `UsageReportExtension/`.

## Rationale
The one boundary that matters most: **the domain is pure and shared.** It is the single
definition the UI, the API, and any tooling agree on. Every leak into it forks the truth.

## How to check
Until the app exists, this file is the spec. Once the code exists, implement
check-architecture (contract in `scripts/SCRIPTS.md`) to inspect the import graph and exit
non-zero on any violation. The check runs in `init` and before any feature is marked passed.
