# Sprint Contract — F010: edge cases

Feature: F010 · Phase: 06 · Lane: single · Depends on: F006, F009 (stacked on F009) · Date: 2026-12-01

## 0. Lane ownership
single lane. Written BEFORE code. Edits Shared/ScheduledBlockHandler, BlockNowViewModel,
ScheduleViewModel, RootView, DeviceActivityMonitorExtension; tests.

## 1. Scope & Acceptance Criteria
`phases/PHASE-06-STATUS-EDGES-DOCS.md` → F010. Map:
- reconcile rule → ScheduledBlockHandlerTests (manual × window × empty plan matrix).
- Overlap (Block now OFF in window, window end with Block now ON) → BlockNowViewModelTests, ScheduledBlockHandlerTests.
- Empty selection / mid-window target edits → BlockNowViewModelTests.targetsChanged.
- Revoke → BlockNowViewModelTests.accessLost; re-approval → ScheduleViewModelTests.resume.
- Monitor unauthorized → ScheduledBlockHandlerTests (injected isAuthorized).
- Status consistency → BlockStatus inputs = the same rule (BlockStatusTests unchanged + reasoning in CHANGELOG).

## 2. Edge cases
Applicable: manual ON/OFF × inside/outside window × empty/non-empty plan; window start/end with
corrupt or missing selection; auth revoked at launch vs. while running; re-approval; schedule
disabled. N/A: input validation (no new input), network, persistence format (no new keys).

## 3. E2E
Device-only for revoke / monitor (BLOCKERS). Simulator: unit tests.

## 4. Plan
reconcile in Shared → monitor uses it (+ auth gate) → Block now / targets / save use it →
accessLost + resume wired from RootView on auth state → tests → tracking.

## 5. Out of scope
Multiple schedules, per-weekday schedules, re-enabling Block now automatically after re-approval.

## 6. Budget & fit
~9 files, ~300 lines (≈55% tests). Rule of three: shield decision now has 4 callers (monitor,
Block now, targets, save) → one Shared function; recorded in DECISIONS.
Neighbors matched: ScheduledBlockHandler (Shared, store + Blocking), FakeBlocker tests.

## 7. Risks
Whether iOS removes ManagedSettings / DeviceActivity monitors on revoke is undocumented — the app
handles both (clears + re-registers); verify on device.
