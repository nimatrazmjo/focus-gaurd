# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: 07 — Commitment lock (01–06 COMPLETE)
- **Active feature(s)**: F012 — commitment lock (IN PROGRESS, branch feat/F012)
- **Overall progress**: 11 / 12 features COMPLETE (92%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F012 | IN PROGRESS | Shared, ViewModels, Views | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-12-02 (feat/F012 after review fixes #23–#29: 190 tests, 9 skipped, 0 fail, 0 warnings, arch clean)
- **init**: n/a (scripts/init.sh not yet implemented; verify.sh covers build + boundaries)
- **Full suite + check-architecture**: green — `./scripts/verify.sh` BUILD SUCCEEDED, 0 warnings, 151 sim tests (8 skipped: 2 × iOS 26.4-only, 6 opt-in renders), entitlements ok, check-architecture clean
- **E2E**: F002 device E2E pending — BLOCKED on DEVELOPMENT_TEAM; simulator-rendered screens in `.harness/evidence/F002/`
- **Git**: feat/F012 @ 9108b3c (review issues #16–#22 fixed + merged into it; not yet on main). main @ 7a32793 (all PRs #1–#12 merged; verify green on main: 151 tests, 0 fail, arch clean)

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: DEVELOPMENT_TEAM unset.

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
