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
**Status**: NOT STARTED
**Depends on**: F006, F009

## F011 — README
**Status**: NOT STARTED
**Depends on**: F010

## Phase completion criteria
F009–F011 COMPLETE with evidence; requirement "Done when" device checklist (BLOCKERS) run when a device is available.
