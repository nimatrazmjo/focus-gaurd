# Sprint Contract — F009: status screen

Feature: F009 · Phase: 06 · Lane: single · Depends on: F006 (stacked on F008) · Date: 2026-12-01

## 0. Lane ownership
single lane. Written BEFORE code (F008 process ruling). Adds FocusGuard/ViewModels/BlockStatus,
FocusGuard/Views/StatusSection; edits HomeView; tests.

## 1. Scope & Acceptance Criteria
`phases/PHASE-06-STATUS-EDGES-DOCS.md` → F009. Map:
- Status content + texts → BlockStatusTests (text built with ScheduleViewModel.timeText formatter).
- Empty targets / overlap / boundaries / overnight → BlockStatusTests.
- Saved-not-draft + refresh → HomeView reads `schedule.saved` + `blockNow.isBlocking` (published) inside `TimelineView(.everyMinute)`; render evidence.
- Access state → section row; denied/notDetermined screens unchanged (AuthorizationViewModelTests).

## 2. Edge cases
Applicable: schedule disabled; now == start (inside) / now == end (outside, next = tomorrow);
overnight window before and after midnight; manual ON + inside window; window on with no targets;
manual ON outside window. N/A: input validation (read-only screen), persistence (reads existing
state), network, concurrency (main-actor view state).

## 3. E2E
Simulator render of the section (4 states); device check: status flips when a window starts with
app open (BLOCKERS checklist).

## 4. Plan
BlockStatus (pure) → StatusSection (dumb) → HomeView wiring → tests → render evidence.

## 5. Out of scope
Reading ManagedSettingsStore to verify shields (F010), auth revoked mid-schedule (F010),
Block now OFF inside window semantics (F010), widgets.

## 6. Budget & fit
~5 files, ~200 lines (≈50% tests). Actual ~225 lines / 6 files: +1 evidence render test, view fix. New surface: BlockStatus (app-only, ViewModels).
Neighbors matched: AppSelectionSection / BlockNowSection dumb-section pattern; ScheduleViewModel.timeText.

## 7. Risks
Wall-clock "Today/Tomorrow" on DST days (same nit as F006 picker); TimelineView minute cadence.
