# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: Phase 02 — Authorization + onboarding
- **Active feature(s)**: F002 — onboarding + authorization (IN REVIEW)
- **Overall progress**: 1 / 11 features COMPLETE (9%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F002 | IN REVIEW | FocusGuard/Views, FocusGuard/ViewModels, FocusGuardTests | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-12-01
- **init**: n/a (scripts/init.sh not yet implemented; verify.sh covers build + boundaries)
- **Full suite + check-architecture**: green — `./scripts/verify.sh` BUILD SUCCEEDED, 0 warnings, 30 sim tests (2 skipped: iOS 26.4-only, opt-in render), entitlements ok, check-architecture clean
- **E2E**: F002 device E2E pending — BLOCKED on DEVELOPMENT_TEAM; simulator-rendered screens in `.harness/evidence/F002/`
- **Git**: branch `feat/F002` (stacked on feat/F001; PR #1 unmerged)

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: DEVELOPMENT_TEAM unset.

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
