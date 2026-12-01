# Sprint Contract — F001: project foundation

Feature: F001 — project foundation
Phase: 01 — Foundation
Lane: single
Depends on: none
Date: 2026-11-30

## 0. Lane ownership
single lane — N/A. Touches core (`Shared/`, `project.yml`) → solo.

## 1. Scope & Acceptance Criteria
- [ ] 4 targets in project.yml, extensions embedded — `xcodegen generate` + build succeeds
- [ ] entitlements (family-controls + app group) on all 4 — grep entitlements files
- [ ] extension point ids + principal classes — Info.plist grep; build links principal classes
- [ ] Shared skeleton in all targets — project.yml sources; build
- [ ] Boundary invariants — `./scripts/check-architecture.sh` exit 0
- [ ] Edge cases: N/A beyond build (no runtime logic yet)
- [ ] E2E: N/A — not user-facing (empty shell)
- [ ] No regressions: `./scripts/verify.sh` exit 0

## 4. Plan
project.yml → entitlements → target stubs → Shared skeleton → scripts → verify.

## 5. Out of scope
Auth, picker, shield logic, schedule logic (Phases 02–06).

## 7. Risks
Unsigned build hides provisioning problems (family-controls needs a team + device) → manual step.
