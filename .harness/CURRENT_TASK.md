# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F013 — pure usage core
**Phase**: 08 — `phases/PHASE-08-USAGE-INSIGHTS.md`
**Depends on**: F012 (gate waived, DECISIONS 2026-12-20)
**Status**: IN PROGRESS (feat/F013 @ 333934b; verify green)

## Exact next step
Evaluator on F013 → fix findings → mark COMPLETE + CHANGELOG → push + PR + review. Then
chore/harness-phase-08 (scope-guard Phase 08, layer rules 2/3/4/7, check-architecture,
check-entitlements) → F014 (UsageReportExtension target + Usage screen) → F015 → F016 → F017 →
F018 (blocked on user: Family Controls distribution request for com.nimat.focusguard.usagereport).
Parked: F012 close-out (Evaluator + device checklist) and App Store resubmit of 1.0 (4).

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
