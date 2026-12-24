# DECISIONS — decision log

Indexes the architecture ADRs (`architecture/decisions/`) and records lighter decisions that
don't need a full ADR. Don't relitigate a decision here without a new one that supersedes it.

## Format
```
DEC-00N (<YYYY-MM-DD>): <decision, stated plainly>. — <why> [ADR-XXXX if applicable]
```

<!-- decisions go below -->

- 2026-12-24 — F017 top apps: rank by this week so far (today included); the delta compares this week's finished days with the same days last week (no delta on the week's first day), as in F015 (evaluator F017 r1: today-partial vs full day leaned green). "New this week" only when the app had no use at all last week (0 and missing read the same).

- 2026-12-20 — F015 headline: the big number is ALWAYS this week's completed-day average; the ↑/↓ % is the paired like-for-like change, and its subline names the paired days when fewer than all (evaluator r1: number changed with last week's data). ~0% shown neutral (gray). Report caps Dynamic Type at xxLarge (fixed host frame).

- 2026-12-20 — Phase 08 "Usage insights" (user request: daily usage chart compared with last week). On-device Screen Time insights are IN scope; telemetry/analytics that leave the device stay banned (requirement.md "analytics" = data collection). Gate waiver: user said "continue one by one to finish all of this" while F012 is IN REVIEW → Phase 08 starts with F012 open.
- 2026-12-20 — Usage data via a DeviceActivityReport extension (ExtensionKit, `com.apple.deviceactivityui.report-extension`), not the iOS 26.4 `DeviceActivityData.activityData` API (26.4+ only, region-gated, extra entitlement) — deferred. The extension has NO App Group and never writes data (sandbox; nothing leaves the report process). Charts = Swift Charts (Apple, iOS 16).
- 2026-12-20 — Week comparison: locale week (`Calendar.firstWeekday`); filter window = first day of last week → start of tomorrow (day-stable so the report doesn't re-query all day); segments bucketed by midpoint with calendar-day arithmetic (DST/time-zone safe); like-for-like average = completed days (before today) with data in BOTH weeks (evaluator F013 r1: separate nil-dropping flipped the arrow); first day of week → no delta; nil = no data ≠ 0. Time-zone shift supported under 12 h (exactly 12 h+ is ambiguous for midpoint bucketing). `todayFilter` moved to F016 (no seam ahead of its user).
- 2026-12-20 — Report extension bundle id `com.nimat.focusguard.usagereport` needs its own Family Controls (Distribution) request (per bundle id) before 1.1 upload — user action. ExtensionKit embeds into `FocusGuard.app/Extensions/`; the release codesign check covers `PlugIns/` AND `Extensions/`.

- 2026-12-09 — Before every App Store upload, export with method app-store-connect and check each bundle's signed entitlements (`codesign -d --entitlements`) for `com.apple.developer.family-controls` — App Review rejects automatically without it (build 3). The development entitlement alone does not cover distribution.

- 2026-12-07 — Release: iPhone-only. TARGETED_DEVICE_FAMILY must be set per target in project.yml (XcodeGen target presets override the project-level value with "1,2"). Shipping 1.0 iPhone-only means iPad can be added later but, once shipped with iPad, never removed.
- 2026-12-07 — Version/build live only in project.yml (MARKETING_VERSION / CURRENT_PROJECT_VERSION); Info.plists reference them. Bump CURRENT_PROJECT_VERSION for every App Store upload.
- 2026-12-07 — One privacy manifest in Shared/ (compiled into all targets) declares UserDefaults reasons 1C8F.1 (App Group) + CA92.1 (.standard fallback); no tracking, no data collected. Re-check if new required-reason APIs are added.
- 2026-12-07 — Store copy says "no in-app unlock" (not "can't be undone"): revoking Screen Time access lifts blocks (guideline 2.3.1).

- 2026-11-30 — ObservableObject (not @Observable): @Observable needs iOS 17; min target is 16.0.
- 2026-11-30 — Swift 5 language mode (SWIFT_VERSION 5.0) on Xcode 27 toolchain: avoids Swift 6 strict-concurrency churn with Screen Time API types.
- 2026-11-30 — "Full suite" = scripts/verify.sh: unsigned generic-iOS build + host-less `FocusGuardTests` unit tests on simulator (Shared logic only; iPhone 17 Pro / iOS 26.2, override via SIM_DEST) + check-architecture. Screen Time runtime behaviour is device-only (manual checklist). Test target is a 5th target beyond the spec's 4 — user asked for simulated tests.
- 2026-11-30 — layer-boundaries rule 6 exempts `FocusGuardTests/` (tests may assert the literal). check-architecture parses imports incl. attributes/scoped imports and reads targets via `xcodegen dump`.
- 2026-11-30 — Entitlements declared as `properties:` in project.yml (XcodeGen rewrites the files on generate); `scripts/check-entitlements.sh` asserts them in verify.
- 2026-12-01 — `AuthorizationStatus.approvedWithDataAccess` (iOS 26.4 SDK) maps to approved. `AuthorizationClient` protocol = test seam (simulator cannot drive AuthorizationCenter). Revoked = `hadAuthorization` App Group flag + not approved now.
- 2026-12-01 — Auth `.checking` state: AuthorizationCenter may report `.notDetermined` briefly at launch; with prior approval we wait (real publish or 1.5 s) before showing revoked. Composition root moved to FocusGuardApp (views no longer reach Shared).
- 2026-12-01 — UI evidence: `scripts/render-evidence.sh <FID>` renders views via ImageRenderer in the simulator test bundle (opt-in, skipped in verify). Test target compiles `FocusGuard/Views`. (SESSION-CHECKLIST Commands row to add on next chore/harness branch.)
- 2026-12-01 — Device-only acceptance items (Screen Time prompt, real revoke, iOS 26.4 statuses, later: shields/web/schedule) are deferred to a device checklist in BLOCKERS.md while DEVELOPMENT_TEAM is unset; features close COMPLETE on simulator evidence + Evaluator PASS, per user direction to keep moving phase to phase. Checklist must be run before the Phase 06 "done when".
- 2026-12-01 — Screenshot evidence via ImageRenderer: it can't draw List/NavigationStack/ProgressView (placeholders) and the host-less bundle has no window scene, so list SECTIONS are rendered inside a VStack; only the List/NavigationStack wrapper is verified on device.
- 2026-12-01 — F005: `BlockPlan` (pure mapping) + `Blocking` protocol seam; picked categories also set `webDomainCategories`; manual block re-applies on target edits and turns off if targets become empty.
- 2026-12-01 — Schedule draft is stored as wall-clock minutes; Dates for DatePicker are derived on demand from an autoupdating calendar (no launch-time snapshot: survives time-zone/DST changes).
- 2026-12-01 — PRs stacked (feat/F00N based on feat/F00N-1) until user authorizes merging.
- 2026-11-30 — Bundle ids: root, .monitor, .shieldconfig, .shieldaction (from BUNDLE_ID_ROOT in project.yml).
- 2026-12-01 — F010: one shield rule `ScheduledBlockHandler.reconcile` (block iff (Block now ON or saved window active) AND plan non-empty, else clear), used by monitor, Block now, target edits, schedule save, resume. Rule of three: 4+ callers had diverging logic (Block now OFF in a window cleared schedule shields). Gated on Screen Time approval (fault log when not approved).
- 2026-12-01 — F010: exactly one schedule (`DeviceActivityName.dailyFocus`; save = stop → start), so schedules can't overlap; "overlap" = Block now × schedule, handled by reconcile.
- 2026-12-01 — F010: on revoke, Block now resets to OFF (shields are gone) and the saved schedule is kept; every approved launch / re-approval re-registers the saved schedule (`ScheduleViewModel.resume`). Block now is not re-enabled automatically.
- 2026-12-01 — F010 round 2 (supersedes the revoke entry and the "gated on approval" clause above): reconcile is NOT gated on AuthorizationCenter (status can be stale at launch / in a fresh extension; a skipped apply silently loses a scheduled block, an unauthorized apply is harmless). A revoke changes no state (Block now + schedule kept; the auth screen covers the UI); every approval / approved launch runs `resume()` → re-register (if enabled) + reconcile, so blocks come back on re-grant.
- 2026-12-01 — F012 (user request, post-MVP Phase 07; supersedes "no early-off" absence in scope-guard): Block now always locks for 1–365 days. Lock end stored as `manualBlockUntil`; the shared rule treats an ended lock as OFF and persists it. Auto-unblock via `DeviceActivityName.lockEnd`, a DAILY repeating 15-min interval at the end's time of day (one interval can't span a year); each boundary re-checks the stored end. Lock end is rounded to the minute so the boundary is never early. A Block now with no stored end (pre-F012) is not locked.
- 2026-12-02 — F012 review #18 (supersedes escape-hatch scope below): `denyAppRemoval` + `requireAutomaticDateAndTime` set only while a Block now commitment lock runs (`Blocking.apply(_:locked:)`, `locked = manualLockEnd != nil`). Schedule windows and legacy Block now leave them nil: blocking deletion of every app during a daily window was undisclosed and an App Review risk.
- 2026-12-02 — F012 review #17: lock end also registered as a one-off `DeviceActivityName.lockEndExact` (full date + calendar + time zone, `repeats: false`) so a time-zone/DST change can't delay auto-unblock ~1 day. Daily `.lockEnd` stays as fallback and is registered first; an exact-schedule failure is only logged (on-device acceptance unverified).
- 2026-12-01 — F012: "locked" = Block now lock running OR inside the saved window (`ScheduledBlockHandler.lockedUntil` = later end). While locked only additions to apps/websites are accepted; the schedule can't be saved during its window. Escape hatches closed while any block is applied (SUPERSEDED 2026-12-02 by #18: only while a Block now lock runs): `application.denyAppRemoval` (blocks deleting ANY app — the only way to keep FocusGuard installed) and `dateAndTime.requireAutomaticDateAndTime`. Revoking Screen Time access in Settings can't be prevented (no API) — documented limit.
- 2026-12-01 — Scope-guard (machinery) still lists Phase 06 as current; update on the next `chore/harness-*` branch to add Phase 07 / F012.
