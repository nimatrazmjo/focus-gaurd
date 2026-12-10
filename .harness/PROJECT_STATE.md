# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: 07 — Commitment lock (01–06 COMPLETE). **Release 1.0: build 3 rejected 2026-12-09 (missing Family Controls distribution entitlement); build 4 uploaded 2026-12-09 with entitlement — awaiting user to attach + resubmit.**
- **Active feature(s)**: F012 — IN REVIEW (merged to main #31, shipped in 1.0; Evaluator PASS + device checklist not yet recorded)
- **Overall progress**: 11 / 12 features COMPLETE (92%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F012 | IN REVIEW | Shared, ViewModels, Views | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-12-07 (main @ a860638 after #33/#34: 190 tests, 9 skipped, 0 fail, check-architecture clean)
- **Full suite + check-architecture**: green — `./scripts/verify.sh`
- **Release**: 1.0 (4) archived + exported (app-store-connect) + uploaded 2026-12-09; exported IPA verified: all 4 bundles signed with Team Store profiles, `com.apple.developer.family-controls` true, get-task-allow false. Builds 1–3 uploaded earlier; 3 rejected. Next upload needs build ≥ 5.
- **Device**: dev build installed on a physical iPhone (devicectl); Block now lock observed working by user. Full device checklist (BLOCKERS) not yet run/recorded.
- **Git**: main @ 6517a8a (PRs through #37 merged; #36 closed, superseded by #37).

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: device checklist (unblocked, not yet run).

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
