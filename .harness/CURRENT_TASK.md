# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F014 — report extension target + usage screen
**Phase**: 08 — `phases/PHASE-08-USAGE-INSIGHTS.md`
**Depends on**: F013 (COMPLETE, PR #39) + chore/harness-phase-08 (PR #40)
**Status**: IN PROGRESS (feat/F014)

## Exact next step
Evaluator on F014 → fix → COMPLETE + CHANGELOG → push + PR (base chore/harness-phase-08).
Then F015 chart (handle "no pair" headline: last week empty → this-week-only average) → F016 →
F017 → F018 (blocked: user Family Controls distribution request for .usagereport, BLOCKERS).
Parked: F012 close-out; 1.0 (4) resubmit.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
