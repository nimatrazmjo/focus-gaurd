# Scope Guard

What is **off-limits right now**. Scope creep is the most common agent failure; this file is
the leash. The active phase is whatever `PROJECT_STATE.md` says. Building ahead of it is a
defect, not initiative. Phases are gated (ROADMAP.md order); a phase's features may not start
until the previous phase's completion criteria pass.

## Current phase: Phase 01 — Foundation

### In scope (current phase only)
- F001 — project.yml (4 targets), entitlements, App Group, `Shared/` skeleton (types only, no logic), `scripts/verify.sh` + `scripts/check-architecture.sh`.

### Off-limits until their phase (do NOT build now)
- Phase 02: authorization calls, onboarding UI.
- Phase 03: FamilyActivityPicker, selection persistence, web-domain UI, applying shields.
- Phase 04: DeviceActivity scheduling, monitor-extension logic.
- Phase 05: shield configuration/action logic (Phase 01 ships empty stubs only).
- Phase 06: status screen, edge cases, README.
- Never (MVP): usage thresholds, Live Activities, widgets, iCloud, analytics, paywall, unlock button, third-party deps.

## Rules of the guard
1. If a task tempts you outside the current phase, stop. Note it in `BLOCKERS.md` (or as a
   future feature in `ROADMAP.md`) and keep going on the active feature.
2. No dependency unless the active feature needs it — record new deps in the sprint contract
   with a justification.
3. Keep ids stable. Don't build seams for later phases — they earn their own (`AGENTS.md`
   rule 6). Build only the current phase.
4. If scope is wrong, propose an edit to this file + `ROADMAP.md` — don't silently expand.
   Record the decision in `DECISIONS.md`.
5. Don't skip a phase's completion criteria. A phase is done only when every feature is
   `COMPLETE` with evidence and the phase smoke test is green.

## The ready set (which features a lane may claim now)
A lane claims only from the **ready set**. A feature is ready iff ALL hold:
1. **Phase unlocked** — it is in the active phase (earlier phases all COMPLETE). Phase gating
   is unchanged by parallel mode; lanes parallelize *within* the phase's ready features.
2. **Deps merged** — every `Depends on:` feature (ROADMAP) is `COMPLETE` **and merged to
   `main`**, not merely passed on a branch. A dep on a branch is not ready (`failure-modes.md`
   "dependency not yet merged"). This is the sequential constraint: dependent features cannot
   run beside the features they depend on; they wait for the merge.
3. **Unclaimed** — no lane already owns it in `LANES.md`.
4. **Module-disjoint** — its owned modules (sprint contract §0) do not overlap any active
   lane's owned set. Two lanes editing the same module would break each other, so they are not
   parallel-safe; serialize them. A feature that must touch the shared core takes the core lock
   and runs alone.
Features with no dependency between them and disjoint modules are the ones that run in
parallel. Dependency chains (`F002` needs `F001`) run sequentially — `F002` only becomes ready
once `F001` is merged. Keep the dependency edges + the parallel groups explicit in
`ROADMAP.md` so the ready set is mechanical, not a judgment call.

## Why so strict
A solid, tested foundation beats half of every phase started. Early substrate multiplies its
shakiness across everything built on top of it. Parallelism never relaxes phase gating or the
dependency order — it only lets *independent* ready features proceed at once.
