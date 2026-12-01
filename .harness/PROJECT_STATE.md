# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: Phase 01 — Foundation
- **Active feature(s)**: F001 — project foundation (IN REVIEW — awaiting human diff review)
- **Overall progress**: 0 / 11 features COMPLETE (0%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F001 | IN REVIEW | project.yml, Shared/, all target dirs, scripts/ | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-11-30
- **init**: n/a (scripts/init.sh not yet implemented; verify.sh covers build + boundaries)
- **Full suite + check-architecture**: green — `./scripts/verify.sh` BUILD SUCCEEDED, 0 warnings, check-architecture clean
- **E2E**: N/A — not user-facing yet; device-only
- **Git**: branch `main` (unborn, no commits). Working tree: DIRTY — awaiting review before first commit

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: DEVELOPMENT_TEAM unset; no git remote (PR loop inert).

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
