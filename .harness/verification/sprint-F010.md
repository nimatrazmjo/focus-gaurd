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
- Revoke → no state change (RootView only resumes on .approved; routing untested, device check); re-approval → ScheduleViewModelTests.resume (enabled, disabled + Block now, failure, error cleared).
- Monitor never gated on auth (round 2) → ScheduledBlockHandlerTests run without any auth seam; extension logs status.
- Status consistency → BlockStatus inputs = the same rule (BlockStatusTests unchanged + reasoning in CHANGELOG).

## 2. Edge cases
Applicable: manual ON/OFF × inside/outside window × empty/non-empty plan; window start/end with
corrupt or missing selection; auth revoked at launch vs. while running; re-approval; schedule
disabled. N/A: input validation (no new input), network, persistence format (no new keys).

## 3. E2E
Device-only for revoke / monitor (BLOCKERS). Simulator: unit tests.

## 4. Plan
reconcile in Shared → monitor uses it → Block now / targets / save use it → resume wired from
RootView on .approved → tests → tracking. (Round 2 removed the auth gate and accessLost.)

## 5. Out of scope
Multiple schedules, per-weekday schedules, re-enabling Block now automatically after re-approval.

## 6. Budget & fit
~9 files, ~300 lines (≈55% tests). Rule of three: shield decision now has 4 callers (monitor,
Block now, targets, save) → one Shared function; recorded in DECISIONS.
Neighbors matched: ScheduledBlockHandler (Shared, store + Blocking), FakeBlocker tests.

## 7. Risks
Whether iOS removes ManagedSettings / DeviceActivity monitors on revoke is undocumented — the app
handles both (clears + re-registers); verify on device.
