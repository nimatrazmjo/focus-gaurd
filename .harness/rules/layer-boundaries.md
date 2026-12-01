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
    <Extension>/      -> Shared -> Apple frameworks
    Shared            -> Foundation, FamilyControls, ManagedSettings, DeviceActivity, os (nothing else)

## The rules (each must be checkable)

1. `Shared/**/*.swift` imports only: Foundation, FamilyControls, ManagedSettings, DeviceActivity, os.
   No SwiftUI/UIKit/ManagedSettingsUI.
2. Extension dirs never import SwiftUI (memory limits). Only `ShieldConfigurationExtension/` may
   import UIKit / ManagedSettingsUI.
3. `project.yml`: extension targets' sources are only their own dir + `Shared`; never `FocusGuard`.
4. `FocusGuard/Views/**` never imports ManagedSettings or DeviceActivity (side effects go through
   ViewModels → Shared). FamilyControls allowed (FamilyActivityPicker).
5. No singletons: `static let shared` appears only in `Shared/AppGroupStore.swift`.
6. The App Group id string `group.com.nimat.focusguard` appears in non-test Swift only in
   `Shared/AppGroupStore.swift` (`FocusGuardTests/` may assert it).

## Rationale
The one boundary that matters most: **the domain is pure and shared.** It is the single
definition the UI, the API, and any tooling agree on. Every leak into it forks the truth.

## How to check
Until the app exists, this file is the spec. Once the code exists, implement
check-architecture (contract in `scripts/SCRIPTS.md`) to inspect the import graph and exit
non-zero on any violation. The check runs in `init` and before any feature is marked passed.
