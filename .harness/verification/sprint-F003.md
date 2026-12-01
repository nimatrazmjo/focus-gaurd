# Sprint Contract — F003: FamilyActivityPicker + persisted selection

Feature: F003 · Phase: 03 · Lane: single · Depends on: F002 (stacked, unmerged) · Date: 2026-12-01

## 0. Lane ownership
single lane — N/A.

## 1. Scope & Acceptance Criteria
See `phases/PHASE-03-SELECTION-BLOCK.md` → F003; each [x] item maps to a SelectionViewModelTests test.

## 2. Edge cases
fresh install, unchanged re-save, relaunch, corrupt data, clear. Non-empty token sets can't be
minted in tests (opaque tokens; probe: crafted token JSON fails to decode) → device checklist.

## 3. E2E
Device-only (picker is system UI).

## 4. Plan
SelectionViewModel (didSet persist) → HomeView + AppSelectionSection → wire in FocusGuardApp.

## 5. Out of scope
Web-domain list (F004), applying shields (F005).

## 6. Budget & fit
~5 files, ~250 lines (half tests). No new surfaces (key `selection` already in DATA_MODEL).

## 7. Risks
Encoded selection from an older OS may fail to decode → falls back to empty (user re-picks).
