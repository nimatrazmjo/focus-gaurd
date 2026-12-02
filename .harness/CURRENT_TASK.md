# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F011 — README: Apple developer/portal steps, distribution entitlement request, device test script
**Phase**: 06 — Status, edge cases, docs
**Depends on**: F010
**Status**: IN REVIEW

## Exact next step
Evaluator review of F011 PR; fix; mark COMPLETE (closes Phase 06 on simulator evidence); device checklist remains (BLOCKERS).

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
