# Sprint Contract — F001: project foundation

Feature: F001 — project foundation
Phase: 01 — Foundation
Lane: single
Depends on: none
Date: 2026-11-30

## 0. Lane ownership
single lane — N/A. Touches core (`Shared/`, `project.yml`) → solo.

## 1. Scope & Acceptance Criteria
- [x] 4 targets in project.yml, extensions embedded — `xcodegen generate` + build succeeds
- [x] entitlements (family-controls + app group) on all 4 — grep entitlements files
- [x] extension point ids + principal classes — Info.plist grep; build links principal classes
- [x] Shared skeleton in all targets — project.yml sources; build
- [x] Boundary invariants — `./scripts/check-architecture.sh` exit 0
- [x] Edge cases: N/A beyond build (no runtime logic yet)
- [x] E2E: N/A — not user-facing (empty shell)
- [x] No regressions: `./scripts/verify.sh` exit 0

## 2. Edge cases
Build-level only: entitlements survive `xcodegen generate`; AppGroupStore missing/corrupt/
type-mismatch reads → nil (unit tests); boundary checker catches attributed/scoped imports.

## 3. E2E
N/A — not user-facing (empty shell).

## 4. Plan
project.yml → entitlements → target stubs → Shared skeleton → scripts → verify.

## 5. Out of scope
Auth, picker, shield logic, schedule logic (Phases 02–06).

## 6. Budget & fit
- Expected diff: ~30 files (mostly generated plists/entitlements + scripts), ~600 lines.
- Neighbors: none (greenfield). New surfaces: App Group keys (DATA_MODEL.md), store/activity names.

## 7. Risks
Unsigned build hides provisioning problems (family-controls needs a team + device) → manual step.
