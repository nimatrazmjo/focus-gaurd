# Sprint Contract — F005: Block now

Feature: F005 · Phase: 03 · Lane: single · Depends on: F003, F004 (stacked) · Date: 2026-12-01

## 0. Lane ownership
single lane — touches Shared/BlockManager (core) → solo.

## 1. Scope & Acceptance Criteria
`phases/PHASE-03-SELECTION-BLOCK.md` → F005; each [x] maps to BlockPlanTests / BlockNowViewModelTests.

## 2. Edge cases
nothing to block, web-only, apps-only, categories-only, picker-web-tokens-only, relaunch while on
(no re-apply), edit while on/off, edit to empty while on, error cleared on next toggle.

## 3. E2E
Device-only: system shields can't be observed in the simulator.

## 4. Plan
BlockPlan (pure) + Blocking protocol + BlockManager (store writes) → BlockNowViewModel → BlockNowSection → HomeView onChange retarget → tests → renders.

## 5. Out of scope
Schedule (F006), custom shield UI (F007/F008), auth-revoked-while-blocking + manual/schedule overlap (F010).

## 6. Budget & fit
~8 files, ~400 lines (≈60% tests). New Shared surface: BlockPlan, Blocking.

## 7. Risks
- Blocking seam has one prod conformer + test fake; F006's monitor extension becomes the 2nd caller.
- Manual block and schedule share the `.focus` store: schedule end would clear a manual block → F010.
- `webDomainCategories` mirrors app categories so category picks also shield their websites (device-verify).
