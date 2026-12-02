# Sprint Contract — F006: daily schedule + monitor extension

Feature: F006 · Phase: 04 · Lane: single · Depends on: F005 (stacked) · Date: 2026-12-01

## 0. Lane ownership
single lane — touches Shared (Schedule, ScheduledBlockHandler) + extension → solo.

## 1. Scope & Acceptance Criteria
`phases/PHASE-04-SCHEDULE.md` → F006; each [x] maps to ScheduleTests / ScheduledBlockHandlerTests / ScheduleViewModelTests.

## 2. Edge cases
overnight, exactly 15 min, 14 min across midnight, same start/end, boundary minutes (start incl, end excl),
nothing to block at start, corrupt selection at start, manual block at end, foreign activity names,
save inside/outside window, move out of window, disable inside/outside, startMonitoring failure + restore,
error cleared on success, summary formatting (U+202F before AM/PM).

## 3. E2E
Device-only: DeviceActivity callbacks don't fire in the simulator.

## 4. Plan
Schedule (Shared) → ScheduledBlockHandler (Shared) → extension adapter → ActivityScheduling seam →
ScheduleViewModel → ScheduleSection → wiring → tests → renders.

## 5. Out of scope
Status screen / next window (F009); auth revoked mid-schedule + manual-off-during-window semantics (F010).

## 6. Budget & fit
~12 files, ~750 lines (≈55% tests). New Shared surface: Schedule (rewritten), ScheduledBlockHandler.
`Blocking` gets its 2nd production caller (monitor extension).

## 7. Risks
- Whether intervalDidStart fires when monitoring starts mid-window is undocumented → app applies itself (idempotent).
- Turning Block now OFF inside a schedule window clears the schedule's shields too (shared store) → F010.
- Overnight DeviceActivitySchedule behaviour is device-unverified.
