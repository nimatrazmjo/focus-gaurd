# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F015 — week comparison chart
**Phase**: 08 — `phases/PHASE-08-USAGE-INSIGHTS.md`
**Depends on**: F014 (COMPLETE, PR #41)
**Status**: IN PROGRESS (feat/F015)

## Exact next step
Evaluator on F015 → fix → COMPLETE + CHANGELOG → push + PR (base feat/F014). Then F016
(todayFilter + hourly chart) → F017 (top apps) → F018 (blocked on user distribution request).
Parked: F012 close-out; 1.0 (4) resubmit.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
