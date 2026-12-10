# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F012 — commitment lock
**Phase**: 07 — `phases/PHASE-07-COMMITMENT-LOCK.md`
**Depends on**: F010 (merged)
**Status**: IN REVIEW (merged #31, shipped in 1.0)

## Exact next step
1.0 (3) rejected 2026-12-09 (no Family Controls distribution entitlement); entitlement approved, 1.0 (4) uploaded 2026-12-09. Next: (a) user: in App Store Connect attach build 4 to 1.0, reply to App Review, resubmit; handle result — if rejected, fix, bump CURRENT_PROJECT_VERSION ≥ 5, upload, resubmit (docs/RELEASE.md); (b) close F012: run the Evaluator on main + record device checklist results (lock start/end, travel/TZ end via `.lockEndExact`, picker merge while locked) → mark COMPLETE in ROADMAP + phase 07 + CHANGELOG.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
