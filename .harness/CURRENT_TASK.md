# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F005 — Block now: BlockManager applies/clears apps + web filter on `.focus` store
**Phase**: 03 — Selection + Block now
**Depends on**: F003, F004
**Status**: IN PROGRESS

## Exact next step
Sprint contract F005 → BlockManager.apply(selection:webDomains:) over a settings seam + BlockNowViewModel + toggle UI + tests.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
