# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F007 — ShieldConfigurationExtension: custom title/subtitle/icon/button
**Phase**: 05 — Shield extensions
**Depends on**: F005
**Status**: IN PROGRESS

## Exact next step
Sprint contract F007 → ShieldContent (Shared, pure strings) + ShieldConfigurationExtension overrides (app, app+category, web, web+category) + tests.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
