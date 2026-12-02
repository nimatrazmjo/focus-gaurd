# Phase 06 — Status, edge cases, docs

## F009 — status screen
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F006

### Acceptance criteria
- [x] Home shows a Status section first: Screen Time access state, whether blocking is active now and why (Block now / schedule until <end>), and the next scheduled window (Today/Tomorrow <start> – <end>, or "No schedule").
- [x] Access state: "Allowed" on Home; not-determined / denied / revoked keep their F002 screens (status is never shown with access missing).
- [x] Schedule window on but nothing selected → status says nothing is being blocked (honest, matches ScheduledBlockHandler skipping an empty plan).
- [x] Status reflects the SAVED schedule (not an unsaved draft), refreshes each minute while visible and immediately after Block now / Save.
- [x] Logic in a pure `BlockStatus` (unit-tested: off, manual, inside/outside window, overnight before/after midnight, start boundary inclusive / end exclusive, disabled, empty targets, manual + window overlap); view is dumb.
- [x] Simulator evidence PNGs in `.harness/evidence/F009/`; check-architecture clean; full verify green.

- [ ] Device: status flips to "Blocking now until …" when a window starts with the app open. (BLOCKERS)

### Evidence expected
`./scripts/verify.sh`; BlockStatusTests; `./scripts/render-evidence.sh` → `.harness/evidence/F009/01..05.png` (section only);
real Home layout in the simulator → `06-home-sim-ios26.2.png`, `07-home-sim-ios17.2.png`.

## F010 — edge cases
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F006, F009

### Acceptance criteria
- [x] One rule decides shields everywhere (Shared `ScheduledBlockHandler.reconcile`): block iff (Block now ON or inside the saved, enabled window) AND the plan is non-empty; otherwise clear. Used by the monitor (start/end), Block now, target edits and schedule save.
- [x] Overlap: Block now OFF inside a schedule window keeps the schedule's shields (re-applies); window end while Block now ON keeps shields.
- [x] Empty selection: Block now refuses (F005, kept); a window with nothing selected clears/keeps nothing; picking apps mid-window applies them immediately; emptying targets mid-window clears.
- [x] Only one schedule exists (`.dailyFocus`, save = stop → start), so schedules can't overlap each other — recorded in DECISIONS.
- [x] Auth revoked: app shows the revoked screen and keeps Block now + the saved schedule untouched (a launch-time `.notDetermined` can be stale, so a revoke never destroys state). On (re)approval and every approved launch, the saved schedule (if enabled) is re-registered with DeviceActivity and shields are always reconciled, so Block now / the window resume. (Revised after Evaluator round 1.)
- [x] Monitor extension never gates on AuthorizationCenter (stale in a fresh extension process; applying without access is harmless) and logs the status at each boundary. (Revised after Evaluator round 1.)
- [x] Status (F009) now matches the shields the app applies in all cases above.
- [x] Unit tests for every item above; check-architecture clean; full verify green.
- [ ] Device: revoke access in Settings mid-window → app shows the revoked screen; re-grant → schedule works again. (BLOCKERS)

### Evidence expected
`./scripts/verify.sh`; ScheduledBlockHandlerTests, BlockNowViewModelTests, ScheduleViewModelTests.

## F011 — README
**Status**: COMPLETE
**Depends on**: F010

### Acceptance criteria
- [x] `README.md` at repo root: what FocusGuard does + MVP scope/limits (one daily schedule, typed domains show Safari's Restricted page, no unlock, Chrome manual).
- [x] Build from source: XcodeGen install, `xcodegen generate`, set `DEVELOPMENT_TEAM` in `project.yml`, open + run on a physical iPhone (Screen Time APIs don't work in the simulator).
- [x] Apple developer steps: 4 App IDs (`com.nimat.focusguard`, `.monitor`, `.shieldconfig`, `.shieldaction`), Family Controls + App Groups (`group.com.nimat.focusguard`) on each, and how to change the bundle root / group for a different team.
- [x] Family Controls **distribution** entitlement request: required for TestFlight/App Store, requested per bundle ID (app + each extension), development entitlement is enough for device testing meanwhile.
- [x] Device test steps covering the requirement's "done when" (FB/IG shielded with custom shield; facebook.com/instagram.com blocked in Safari, Chrome manual; schedule applies/clears with app closed) + the edge cases; points to BLOCKERS checklist for the full list.
- [x] Developer workflow: `./scripts/verify.sh`, `./scripts/render-evidence.sh`, architecture/layer rules, `.harness/`.
- [x] Every command/path/ID in the README is checked against the repo (project.yml, scripts, entitlements).

### Evidence expected
Evaluator cross-checks README facts against project.yml / scripts / entitlements; `./scripts/verify.sh` green (no code change).

## Phase completion criteria
**Phase status**: COMPLETE on simulator evidence (2026-12-01); device checklist pending (BLOCKERS).
F009–F011 COMPLETE with evidence; requirement "Done when" device checklist (BLOCKERS) run when a device is available.
