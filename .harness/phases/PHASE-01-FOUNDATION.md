# Phase 01 — Foundation

Acceptance criteria for Phase 01 features. Later phases: `PHASE-0N-*.md`, created when the
phase starts.

## F001 — project foundation
**Status**: IN REVIEW
**Depends on**: none

### Acceptance criteria
- [x] `project.yml` defines 4 targets: FocusGuard (app), DeviceActivityMonitorExtension,
      ShieldConfigurationExtension, ShieldActionExtension; extensions embedded in the app.
- [x] Bundle id root `com.nimat.focusguard` defined once in project.yml; extension ids derive from it.
- [x] Every target has an `.entitlements` file with `com.apple.developer.family-controls` = true
      and App Group `group.com.nimat.focusguard`.
- [x] Extension Info.plists declare correct `NSExtensionPointIdentifier` + principal class.
- [x] iOS 16.0 deployment target, Swift 5 language mode, no third-party deps.
- [x] `Shared/` compiled into all 4 targets with skeleton: AppGroupStore, BlockManager, Schedule,
      `ManagedSettingsStore.Name.focus`, `DeviceActivityName`, Log.
- [x] `xcodegen generate` succeeds; `.xcodeproj` gitignored.
- [x] `scripts/verify.sh` (xcodegen + unsigned generic-iOS build + check-architecture) exits 0.
- [x] `scripts/check-architecture.sh` enforces `rules/layer-boundaries.md` and exits 0.
- [x] E2E: N/A — not user-facing (blank app shell). Device launch is a manual check.

### Evidence expected
`./scripts/verify.sh` output tail (`** BUILD SUCCEEDED **`, `check-architecture: clean`).

## Phase completion criteria
F001 `COMPLETE` with evidence + human diff review (user working method) before Phase 02.
