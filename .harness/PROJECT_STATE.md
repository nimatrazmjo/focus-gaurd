# PROJECT STATE — MASTER FILE

> Read this first, every session. Rewrite it for a cold reader before you stop.

## Where we are
- **Phase**: 08 — Usage insights (F012/Phase 07 gate waived by user 2026-12-20; 01–06 COMPLETE). **Release: 1.0 (4) Ready for Distribution (approved). 1.1 (5) Waiting for Review (submitted 2026-12-24).**
- **Active feature(s)**: F013–F017 COMPLETE and merged to main (stack #39–#45 landed via feat/F018 → main, full suite green on integrated main 2026-12-24). F018 IN REVIEW (1.1 (5) submitted to App Review 2026-12-24). F012 still IN REVIEW (Evaluator round 1 REVISE 3.3; fixes merged in #49; device checklist outstanding).
- **Overall progress**: 16 / 18 features COMPLETE (89%)
- **Parallel mode**: `MAX_LANES=1` (off) — see `LANES.md`. The lane dashboard below mirrors it.

## Lanes (dashboard — authoritative detail in `LANES.md`)
| Lane | Feature | Status | Owned modules | Runtime | Queue |
|---|---|---|---|---|---|
| single | F018 | IN REVIEW | project.yml, scripts/check-release.sh, docs | claude | — |
<!-- one row per active lane when MAX_LANES>1; integration queue order in the Queue column -->

## Last verified
- **Date**: 2026-12-24 (chore/build-6: 239 tests, 12 skipped, 0 fail, check-architecture clean)
- **Full suite + check-architecture**: green — `./scripts/verify.sh`
- **Release**: 1.0 (4) archived + exported (app-store-connect) + uploaded 2026-12-09; exported IPA verified: all 4 bundles signed with Team Store profiles, `com.apple.developer.family-controls` true, get-task-allow false. Builds 1–3 uploaded earlier; 3 rejected. 1.1 (5) uploaded 2026-12-24. 1.1 (6) prepared 2026-12-24 in build/release-6, not uploaded.
- **Device**: dev build installed on a physical iPhone (devicectl); Block now lock observed working by user. Full device checklist (BLOCKERS) not yet run/recorded.
- **Git**: main @ fe1fc14 (PR #50 merged); chore/build-6 holds the build bump; scrolling confirmed on iPhone 2026-12-24.

## Next step
See CURRENT_TASK.md.

## Open blockers
See `BLOCKERS.md`: device checklist (unblocked, not yet run).

## Notes for the next agent
Xcode 27.2 needed `xcodebuild -runFirstLaunch` once. `.xcodeproj` is generated — run `xcodegen generate`. Spec source: `/requirement.md`.
