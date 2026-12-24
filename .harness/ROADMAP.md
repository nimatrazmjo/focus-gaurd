# ROADMAP

All features across all phases, with permanent ids and status. This is the source of truth
for **scope**. Statuses: `NOT STARTED` · `IN PROGRESS` · `BLOCKED` · `IN REVIEW` ·
`COMPLETE` · `DEPRECATED`.

**Progress**: 16 / 18 COMPLETE (89%)

> Source: `/requirement.md`. Requirement phases 1–6 map 1:1 to harness phases 01–06.

## Scheduling notation (mark every feature)
Each feature carries two tags so sequential vs. parallel vs. waiting is mechanical, not a guess:
- **`deps:`** — the features it must **wait for** (they must be `COMPLETE` **and merged to
  `main`**, not merely passed on a branch). `deps: none` = nothing to wait for. This is the
  only thing that forces order.
- **`par:`** — a parallel-group tag. Features sharing a `par:` tag are intended to run **at the
  same time** in separate lanes; the harness allows it only if they also have no `deps:` between
  them and disjoint modules (sprint-contract §0). `par: solo` = must run **alone** (it touches
  the shared/pure core — take the core lock, no other lane active).

How they combine, per feature:
- **PARALLEL** — `deps:` satisfied (or none) and a shared `par:` group with others → claimable
  now, runs beside its group-mates.
- **SEQUENTIAL** — listed in another feature's `deps:` / has `deps:` of its own → runs in that
  order; the dependent one **waits** until its deps merge.
- **WAITING (blocked-until)** — `deps:` not yet merged, or `par: solo` while another lane is
  active, or its phase not unlocked → not in the ready set yet; it waits.
Phase gating always holds on top of this: a later phase never starts before the current phase's
completion criteria pass. `lane ready` (scripts/SCRIPTS.md) computes the live ready set from
these tags + `LANES.md`.

## Phase 01 — Foundation (project + targets)
- [x] **F001** — XcodeGen `project.yml`, 4 targets, entitlements, App Group, `Shared/` skeleton, verify + check-architecture scripts — `deps: none` · `par: solo` — `COMPLETE`

## Phase 02 — Authorization + onboarding
- [x] **F002** — onboarding UI, `.individual` auth request, denied/revoked handling — `deps: F001` · `par: solo` — `COMPLETE`

## Phase 03 — Selection + Block now
- [x] **F003** — FamilyActivityPicker, persist selection in App Group, show app/category counts — `deps: F002` · `par: B` — `COMPLETE`
- [x] **F004** — web domains: defaults + add/remove UI, persisted — `deps: F002` · `par: B` — `COMPLETE`
- [x] **F005** — Block-now toggle: BlockManager applies/clears apps + web filter on `.focus` store — `deps: F003, F004` · `par: solo` — `COMPLETE`

## Phase 04 — Schedule
- [x] **F006** — daily schedule UI + `DeviceActivityCenter.startMonitoring`; monitor ext applies at intervalDidStart, clears at intervalDidEnd — `deps: F005` · `par: solo` — `COMPLETE`

## Phase 05 — Shield extensions
- [x] **F007** — ShieldConfigurationExtension: custom title/subtitle/icon/button — `deps: F005` · `par: C` — `COMPLETE`
- [x] **F008** — ShieldActionExtension: primary → `.close` — `deps: F005` · `par: C` — `COMPLETE`

## Phase 06 — Status, edge cases, docs
- [x] **F009** — status screen: auth state, active block, next window — `deps: F006` · `par: D` — `COMPLETE`
- [x] **F010** — edge cases: empty selection, auth revoked mid-schedule, overlapping schedules (incl. Block now OFF inside a schedule window clears the schedule's shields; status must match live shields) — `deps: F006, F009` · `par: solo` — `COMPLETE`
- [x] **F011** — README: Apple developer/portal steps, distribution entitlement request, device test script — `deps: F010` · `par: solo` — `COMPLETE`

## Phase 07 — Commitment lock (post-MVP, user request 2026-12-01)
- [ ] **F012** — lock Block now 1–365 days (auto-unblock at end), lock edits during locks/windows, deny app removal + manual clock — `deps: F010` · `par: solo` — `IN REVIEW` (merged #31, shipped in 1.0; Evaluator PASS + device checklist not yet recorded)

## Phase 08 — Usage insights (post-MVP, user request 2026-12-20; F012 gate waived)
- [x] **F013** — pure usage core: UsageWindow, UsageComparison, UsageFormat, UsageReportContextID + tests — `deps: F012 (waived)` · `par: solo` — `COMPLETE`
- [x] **F014** — UsageReportExtension (ExtensionKit) target, layer/entitlement checks, Home → Usage screen hosting the report — `deps: F013` · `par: solo` — `COMPLETE`
- [x] **F015** — week-comparison chart (this vs last week per weekday, avg delta headline) — `deps: F014` · `par: solo` — `COMPLETE`
- [x] **F016** — today-by-hour chart — `deps: F015` · `par: solo` — `COMPLETE`
- [x] **F017** — top 5 apps this vs last week — `deps: F015` · `par: solo` — `COMPLETE`
- [ ] **F018** — release 1.1 (distribution entitlement for .usagereport, build ≥5, codesign Extensions/) — `deps: F015` · `par: solo` — `BLOCKED` (user: archive + upload 1.1; entitlement Assigned)

## Parallel plan (the explicit schedule — derive from the tags, keep in sync)
MAX_LANES=1 → build order: F001 → F002 → {F003, F004} → F005 → F006 → {F007, F008} → F009 → F010 → F011.

Runs IN PARALLEL (only if MAX_LANES>1): Group B: F003 ‖ F004 · Group C: F007 ‖ F008.

Runs SEQUENTIALLY: F002 waits F001 · F005 waits F003+F004 · F006 waits F005 · F007/F008 wait F005
(+ Phase 04 gate) · F009 waits F006 · F010 waits F006+F009 · F011 waits F010.

WAITING: every phase N+1 until phase N completion criteria pass; `solo` features hold the core
lock (touch `Shared/` or `project.yml`).

Per user working method: STOP after each phase for human diff review before the next.

<!-- … add phases until the product is covered … -->
