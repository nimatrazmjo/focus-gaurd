# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F010 — edge cases: empty selection, auth revoked mid-schedule, overlapping schedules
**Phase**: 06 — Status, edge cases, docs
**Depends on**: F006, F009
**Status**: NOT STARTED

## Exact next step
Branch feat/F010 off feat/F009; write F010 acceptance + sprint-F010 contract BEFORE code. Known inputs: Block now OFF inside window clears schedule shields; picks made mid-window not applied; status must reflect live shields; auth revoked mid-schedule.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
