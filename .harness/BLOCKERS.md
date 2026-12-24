# BLOCKERS — what's stuck

Open blockers first. Close a blocker by moving it to Resolved with the fix + date. A parked
out-of-scope temptation (scope-guard) also lands here until it becomes a real ROADMAP feature.

## Open
- 2026-12-20 — [RESOLVED 2026-12-24: 1.1 (5) uploaded + submitted] USER ACTION (blocks F018 upload): [entitlement DONE 2026-12-24: App ID
  com.nimat.focusguard.usagereport registered, Family Controls (Distribution) Assigned; remaining:
  archive/export/upload] request Family Controls (Distribution) for
  `com.nimat.focusguard.usagereport` (README §2), then enable it on that App ID + regenerate
  distribution profiles. Without it App Review rejects 1.1 (same as build 3).
  F018 prep done (1.1/5, check-release.sh, docs). After approval: Archive → Export →
  `./scripts/check-release.sh FocusGuard.ipa` → upload → F018 COMPLETE.
- 2026-12-20 — PHASE 08 DEVICE CHECKLIST (F014–F017; simulator always shows a blank report):
  (layout changed 2026-12-24: Week / Today / Apps switch, one report at a time, scrolls inside the report)
  Drag from the middle of each chart scrolls/bounces first try, 5×; edge swipe goes back; loaded report shows
  no "Taking longer" text after 15 s; VoiceOver does not read "Loading usage…" once loaded.
  Home → "Screen time" opens Usage screen; report appears within seconds (spinner
  until then); today's total ≈ Settings › Screen Time (small differences expected); weekday bars
  match Screen Time week view; background + foreground refreshes; past midnight with the screen
  open the new day appears; first weekday rolls last week correctly; change time zone in
  Settings → no day doubled/lost; Screen Time off / fresh device → "No Screen Time data yet";
  revoke access → auth screen, report hidden; kill + relaunch → no permanently blank report;
  Console subsystem com.nimat.focusguard category usage shows "week report: N segments" and
  refresh lines (no durations/app names); debugger: attach by name UsageReportExtension.
  Accessibility: VoiceOver reads each bar ("Tue, This week, 3h") and the delta ("down 28 percent");
  largest Dynamic Type — text grows, report scrolls, nothing cut off; dark mode readable.
  F016: "Today" tab: bars ≈ Screen Time's hourly view; current hour
  faded; total + busiest hour right; the open tab reloads on foreground and at midnight; Console
  "hourly report: N segments"; screen left open past the hour → reopen/foreground updates the
  current hour; VoiceOver reads "<hour>, <duration>"; largest text scrolls.
  F017: "Apps" tab shows real app names + icons (Label(token)); order ≈ Screen
  Time's "Most used" for this week; deltas vs last week's same days plausible; "new this week"
  for apps not used at all last week; no duplicate rows for one app; Console "top apps report: N
  app-days"; largest text scrolls.
- 2026-12-24 — F012 DEVICE CHECKLIST (blocks F012 COMPLETE; save dated results + screenshots/Console
  lines in `.harness/evidence/F012/`). Shortest lock is 1 day: expiry needs a real 24 h wait.
  WARNING: starting a lock really blocks the picked apps for ≥1 day and stops deleting ANY app.
  1. Block now → duration sheet: stepper 1–365, quick picks, end date updates; Cancel leaves it off.
  2. Start 1 day → toggle disabled, "Locked until …", Status "(locked)", apps shielded.
  3. Remove app/site refused, adding works; FocusGuard can't be deleted; Settings › Date & Time
     automatic switch can't be turned off.
  4. Relaunch and revoke + re-grant Screen Time mid-lock → lock and shields return, same end.
  5. BEFORE the end: connect the iPhone to the Mac, start streaming in Console with Action › Include
     Info Messages on (info lines aren't kept, so they can't be read afterwards).
     Force-quit before the end → shields clear by themselves at the end; Console (subsystem
     com.nimat.focusguard, category monitor) shows which of `lockEndExact` / `lockEnd` fired.
  6. Afterwards: toggle off, apps deletable, automatic time editable.
  7. Plain schedule window without Block now: deleting an app still works (#18).
- 2026-12-01 — DEVICE CHECKLIST (unblocked 2026-12-03: team set, app installed on device; not yet run/recorded): F002 fresh install → Allow →
  home; Settings revoke → "Access Turned Off"; relaunch while approved shows no "turned off"
  flash; iOS 26.4+ approvedWithDataAccess routes to home. F003: pick FB + IG → "Apps 2";
  relaunch keeps selection; Clear resets; home list renders (no host-less screenshot possible).
  F004: add site via keyboard (Return + Add), swipe-delete, Restore Defaults; TextField looks right.
  F005 (core "done when"): pick FB+IG, Block now ON → both apps shielded; facebook.com,
  instagram.com, m.facebook.com blocked in Safari (+ Chrome manual); www.facebook.com subdomain?;
  OFF → all unblocked; relaunch while ON keeps shields + toggle on; category pick shields its sites;
  edit selection while ON re-shields; >50 apps picked (token cap?); picker web token + filter on
  same domain (shield vs restricted page?); Safari Private Browsing with filter on.
  F006 ("done when" #3): save a window starting in ~2 min, force-quit app → shields appear at
  start, clear at end; overnight window; save while inside window applies now; Block now ON
  across window end keeps shields; Console.app subsystem com.nimat.focusguard category monitor.
  F007: shield shows "<App> is blocked", red shield icon, dark background, single Close button
  on FB/IG and on a website SELECTED IN THE PICKER; no unlock button. Typed-list domains
  (facebook.com etc.) show Safari's "Restricted" page instead — expected.
  F008: tap Close on FB/IG shield → back to Home Screen; reopen → still shielded; Close on a
  picker-selected website shield in Safari; Console.app subsystem com.nimat.focusguard category
  shield shows one line per tap; on iOS ≥26.4 run ShieldActionPolicyTests (submenu → .none).
  F009: Home Status shows "Allowed"; Block now ON → "Blocking now (Block now is on)"; with app
  open, status flips to "Blocking now until <end>" within a minute of a window starting; typing a
  domain / an open time picker survives a minute tick.
  F010: inside a window, Block now ON then OFF → FB/IG stay shielded until window end; pick an
  app mid-window → shielded at once; revoke Screen Time in Settings mid-window → app shows the
  revoked screen; re-grant → Block now/window shields return at once and the schedule fires next
  window (Console: category block "reconcile" lines, monitor logs auth=… at each boundary); revoke
  + re-grant while the app is backgrounded (no state change seen) → shields after next launch?;
  relaunch inside a window → no visible shield flicker from resume's stop→start.
```
(id | opened | feature | description | what would unblock it)
--- none ---
```

## Resolved
- 2026-12-03 — DEVELOPMENT_TEAM: set to JWM7HLYZ68 in project.yml (PR #14); device install + App Store distribution signing work.
- 2026-11-30 — git remote: origin = github.com/nimatrazmjo/focus-gaurd.
```
(id | resolved | how)
--- none ---
```
