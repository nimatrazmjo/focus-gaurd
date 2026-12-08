# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: 07 — Commitment lock (01–06 COMPLETE). **Release 1.0 (build 3) submitted to App Review 2026-12-07.**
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
- **Release**: App Store archive 1.0 (3), iPhone-only, privacy manifest in all 4 bundles; uploaded + submitted. Builds 1 and 2 also uploaded (not attached); next upload needs build ≥ 4.
- **Device**: dev build installed on a physical iPhone (devicectl); Block now lock observed working by user. Full device checklist (BLOCKERS) not yet run/recorded.
- **Git**: main @ a860638 (PRs through #34 merged).

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: device checklist (unblocked, not yet run).

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
