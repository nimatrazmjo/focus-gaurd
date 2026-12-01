# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F001 — project foundation (project.yml, 4 targets, entitlements, App Group, Shared skeleton)
**Phase**: 01 — Foundation
**Depends on**: none
**Status**: IN REVIEW

## Exact next step
Evaluator (separate agent) reviews PR for feat/F001; fix findings; mark COMPLETE; start F002 (onboarding + auth). Workflow per user: always PR, sim tests, verify, separate-agent review, continue.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
