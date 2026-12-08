# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F012 — commitment lock
**Phase**: 07 — `phases/PHASE-07-COMMITMENT-LOCK.md`
**Depends on**: F010 (merged)
**Status**: IN REVIEW (merged #31, shipped in 1.0)

## Exact next step
1.0 (3) is in App Review (submitted 2026-12-07). Next: (a) handle the review result — if rejected, fix, bump CURRENT_PROJECT_VERSION ≥ 4, upload, resubmit (docs/RELEASE.md); (b) close F012: run the Evaluator on main + record device checklist results (lock start/end, travel/TZ end via `.lockEndExact`, picker merge while locked) → mark COMPLETE in ROADMAP + phase 07 + CHANGELOG.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
