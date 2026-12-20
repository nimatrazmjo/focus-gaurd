# Scope Guard

What is **off-limits right now**. Scope creep is the most common agent failure; this file is
the leash. The active phase is whatever `PROJECT_STATE.md` says. Building ahead of it is a
defect, not initiative. Phases are gated (ROADMAP.md order); a phase's features may not start
until the previous phase's completion criteria pass.

## Current phase: Phase 08 — Usage insights (Phase 07 gate waived by user, DECISIONS 2026-12-20)

### In scope (current phase only)
- F013 — pure usage core (Shared): window/filter, week comparison, formatting, context ids.
- F014 — UsageReportExtension (ExtensionKit) target + Home → Usage screen hosting the report.
- F015 — week-comparison chart (this vs last week per weekday + headline delta).
- F016 — today-by-hour chart.
- F017 — top 5 apps this vs last week.
- F018 — release 1.1 (distribution entitlement for .usagereport, codesign `Extensions/`).
- Still open from Phase 07: F012 close-out (Evaluator + device checklist).

### Off-limits (do NOT build now)
- Usage data leaving the device in any form: network, App Group writes from the report
  extension, export/share of numbers, telemetry/analytics SDKs.
- iOS 26.4 `DeviceActivityData.activityData` direct API (deferred, DECISIONS 2026-12-20).
- Usage thresholds / time limits (DeviceActivityEvent), Live Activities, widgets, iCloud,
  paywall, unlock button, third-party deps.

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
