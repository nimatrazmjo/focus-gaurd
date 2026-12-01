# Phase 04 — Schedule

## F006 — daily schedule + monitor extension
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F005

### Acceptance criteria
- [x] Schedule model: daily start/end (minutes since midnight), enabled flag; overnight windows supported; validation (same start/end, < 15 min, out of range).
- [x] Save registers `DeviceActivityCenter.startMonitoring(.dailyFocus, during: DeviceActivitySchedule(start, end, repeats: true))` after stopping the old one; disabling stops monitoring; schedule persisted to App Group.
- [x] Monitor extension `intervalDidStart` → applies BlockPlan from App Group (selection + web list) on the `.focus` store; nothing to block → skips.
- [x] `intervalDidEnd` → clears, except while a manual Block now is active (shared store).
- [x] Saving while "now" is inside the new window applies immediately; moving/disabling out of a window we're inside clears (respecting manual block).
- [x] `startMonitoring` failure → error message, previous schedule kept + re-registered, edit kept for retry; every MonitoringError mapped.
- [x] Extension logic lives in Shared `ScheduledBlockHandler` (unit-tested); extension is a thin adapter, no SwiftUI.
- [ ] Device: window applies + clears with the app closed (incl. overnight); "done when" #3. (BLOCKERS)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`; ScheduleTests + ScheduledBlockHandlerTests + ScheduleViewModelTests; `.harness/evidence/F006/01..03.png`
(Toggle + DatePickers draw as ImageRenderer placeholders; summary/error/footer text is real).

## Phase completion criteria
F006 COMPLETE with evidence; device schedule check recorded when a device is available. — MET 2026-12-01 (simulator evidence; device pending).
