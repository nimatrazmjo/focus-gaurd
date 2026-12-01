# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: Phase 06 — Status, edge cases, docs (Phase 05 COMPLETE)
- **Active feature(s)**: F009 — status screen (IN PROGRESS)
- **Overall progress**: 8 / 11 features COMPLETE (73%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F009 | IN PROGRESS | FocusGuard (Views/ViewModels), Shared, FocusGuardTests | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-12-01
- **init**: n/a (scripts/init.sh not yet implemented; verify.sh covers build + boundaries)
- **Full suite + check-architecture**: green — `./scripts/verify.sh` BUILD SUCCEEDED, 0 warnings, 125 sim tests (7 skipped: 2 × iOS 26.4-only, 5 opt-in renders), entitlements ok, check-architecture clean
- **E2E**: F002 device E2E pending — BLOCKED on DEVELOPMENT_TEAM; simulator-rendered screens in `.harness/evidence/F002/`
- **Git**: branch `feat/F008` (stacked F001→…→F008; PRs #1–#8 unmerged)

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: DEVELOPMENT_TEAM unset.

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
