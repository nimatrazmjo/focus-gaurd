# CURRENT TASK

> Per lane. With `MAX_LANES=1` this is the single task in the main tree; in parallel mode each
> worktree carries its own `CURRENT_TASK.md` on its branch. `LANES.md` indexes all lanes.

**Lane**: single
**Feature**: F018 — release 1.1
**Phase**: 08 — `phases/PHASE-08-USAGE-INSIGHTS.md`
**Depends on**: F015–F017 (COMPLETE, PRs #42–#44)
**Status**: IN REVIEW — 1.1 (5) submitted to App Review 2026-12-24 (auto-release on approval).

## Exact next step
PR #50 merged. 1.1 (6) archived + exported + gated in build/release-6 (not uploaded). User OK →
upload (exportArchive with build/release-6/export-upload.plist), remove 1.1 (5) from review, attach 6,
paste What's New + review notes from docs/APP_STORE_METADATA.md, resubmit.
Until then 1.1 (5) stays in App Review. Approved → mark F018 COMPLETE (CHANGELOG) + Phase 08 done once
the PHASE 08 DEVICE CHECKLIST (BLOCKERS) is run. Rejected → read notes, fix, use build 6 (or bump to 7 if 6 is uploaded).
F012 close-out: Evaluator REVISE 3.3 (2026-12-24); code fixes merged (#49). Now needs the
F012 DEVICE CHECKLIST (BLOCKERS, human), then Evaluator round 2.

## Acceptance (summary)
See the phase file `phases/PHASE-XX-*.md` for the full criteria and the signed
`verification/sprint-contract.md` for this feature.

## Definition of done
Every acceptance item met + evidence in `CHANGELOG.md` + Evaluator PASS + check-architecture
clean + PR reviewed clean + merged to `main` via the integration queue with the full suite
green on the integrated main, claim released (`AGENTS.md` → Definition of done).
