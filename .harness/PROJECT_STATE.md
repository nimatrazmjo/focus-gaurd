# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: 08 — Usage insights (F012/Phase 07 gate waived by user 2026-12-20; 01–06 COMPLETE). **Release 1.0: build 3 rejected 2026-12-09 (missing Family Controls distribution entitlement); build 4 uploaded 2026-12-09 with entitlement — awaiting user to attach + resubmit.**
- **Active feature(s)**: F013–F017 COMPLETE and merged to main (stack #39–#45 landed via feat/F018 → main, full suite green on integrated main 2026-12-24). F018 BLOCKED (entitlement Assigned 2026-12-24; waits on user archive + upload 1.1 (5)). F012 still IN REVIEW.
- **Overall progress**: 16 / 18 features COMPLETE (89%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F018 | BLOCKED | project.yml, scripts/check-release.sh, docs | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-12-07 (main @ a860638 after #33/#34: 190 tests, 9 skipped, 0 fail, check-architecture clean)
- **Full suite + check-architecture**: green — `./scripts/verify.sh`
- **Release**: 1.0 (4) archived + exported (app-store-connect) + uploaded 2026-12-09; exported IPA verified: all 4 bundles signed with Team Store profiles, `com.apple.developer.family-controls` true, get-task-allow false. Builds 1–3 uploaded earlier; 3 rejected. Next upload needs build ≥ 5.
- **Device**: dev build installed on a physical iPhone (devicectl); Block now lock observed working by user. Full device checklist (BLOCKERS) not yet run/recorded.
- **Git**: feat/F013 @ 333934b (off main @ 33d6840). F013 verify 2026-12-20: 210 tests, 9 skipped, 0 fail, check-architecture clean.

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: device checklist (unblocked, not yet run).

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
