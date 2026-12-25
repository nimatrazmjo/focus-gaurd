# Phase 08 — Usage insights (post-MVP, user request 2026-12-20)

User: "add a graph on daily usage of my device, it should be chart, diagram and compare with
the last week". Plan reviewed by a Plan agent (DECISIONS 2026-12-20). Data comes only from a
DeviceActivityReport extension (sandboxed: the app never reads the numbers; nothing leaves the
device). Charts = Apple Swift Charts (iOS 16).

Gate waiver: F012 is still IN REVIEW (device checklist + Evaluator not recorded). User asked to
"continue one by one to finish all of this" → Phase 08 starts with F012 open (DECISIONS 2026-12-20).

## F013 — pure usage core (Shared)
**Status**: COMPLETE · **Depends on**: F012 (waived) · `par: solo`

### Acceptance criteria
- [x] `UsageWindow.comparisonInterval(now:calendar:)` = first day of LAST week (locale `firstWeekday`) → start of tomorrow; same value for any two `now` on one day.
- [x] `UsageWindow.filter(now:calendar:)` = `.daily(during: comparisonInterval)`, users `.all`, devices `[.iPhone]`.
- [x] `UsageComparison` builds 7 weekday pairs in locale order: this week / last week duration, `nil` = no data (distinct from 0), future days nil, today flagged.
- [x] Like-for-like averages: this week's COMPLETED days (before today; today is partial) that have data in BOTH weeks vs the same weekdays of last week; delta fraction nil when last week has no data or 0, and on the week's first day.
- [x] Segments bucketed by midpoint + calendar day arithmetic (DST 23 h / 25 h days, time-zone shift of under 12 h stays on its day (exactly 12 h+ is ambiguous: out of scope)); out-of-window segments ignored; multiple data sets summed.
- [x] `UsageFormat`: duration text ("3h 12m", "45m", "<1m", "0m") and delta text ("↑12%", "↓8%", "—").
- [x] `UsageReportContextID` raw ids unique and stable (cross-process contract host ↔ extension).
- [x] Unit tests for all above (firstWeekday 1/2, DST spring/fall, year boundary); check-architecture clean; full verify green.

## F014 — report extension target + usage screen
**Status**: COMPLETE · **Depends on**: F013 · `par: solo`

### Acceptance criteria
- [x] New ExtensionKit target `UsageReportExtension` (`extensionkit-extension`, bundle `$(BUNDLE_ID_ROOT).usagereport`, point `com.apple.deviceactivityui.report-extension`), entitlements family-controls only — NO App Group; embedded in `FocusGuard.app/Extensions/`.
- [x] Layer rules amended + enforced: rule 2 exception (report extension must use SwiftUI; allow-list), rule 3 covers the new target, rule 4 `FocusGuard/Reports/` carve-out, rule 7 (extension never touches AppGroupStore/UserDefaults/URLSession/FileManager; Charts only there).
- [x] check-entitlements covers the 5th file and asserts the App Group is absent.
- [x] Home row "Screen time" pushes a Usage screen that hosts the report (fixed height, loading placeholder behind it, refresh on foreground + day change); footer says data stays on this iPhone. (2026-12-24, user request: reports now inline at the end of Home, no pushed screen.)
- [x] Views never import DeviceActivity (report injected from the composition root).
- [x] README: 5th bundle id + distribution entitlement request.

## F015 — week comparison chart
**Status**: COMPLETE · **Depends on**: F014 · `par: solo`

### Acceptance criteria
- [x] Grouped bars per weekday: last week (gray) vs this week (accent); today marked "so far"; future days empty; dashed rule at last week's daily average; y axis hours.
- [x] Headline: this week's daily average with ↑/↓ % vs last week (like-for-like) + "Today so far X · last <weekday> Y".
- [x] Empty state "No Screen Time data yet" when all values are nil.
- [x] VoiceOver label per weekday.
- [x] Evidence renders: full week, partial week, empty, heavy (>12 h).

## F016 — today by hour
**Status**: COMPLETE · **Depends on**: F015 · `par: solo`

### Acceptance criteria
- [x] `UsageWindow.todayFilter` = `.hourly(during: today)` (moved from F013, evaluator round 1); 24 hourly bars for today, current hour highlighted; empty state; pure bucketing in Shared with tests; evidence renders.

## F017 — top apps this week vs last week
**Status**: COMPLETE · **Depends on**: F015 · `par: solo`

### Acceptance criteria
- [x] Top 5 apps by this week's duration so far; delta = this week's completed days vs the same days last week (no delta on the first day; evaluator F017 r1); "new this week" only when unused all last week; stable tie order; app shown via `Label(token)`; pure ranking in Shared (generic key) with tests; evidence renders.

## F018 — release 1.1
**Status**: IN REVIEW (1.1 (6) submitted to App Review 2026-12-24; COMPLETE on approval) · **Depends on**: F015 (+F016/F017) · `par: solo`

### Acceptance criteria
- [x] Family Controls (Distribution) granted for `com.nimat.focusguard.usagereport` (App ID registered 2026-12-24; capability Assigned).
- [x] MARKETING_VERSION 1.1, CURRENT_PROJECT_VERSION ≥ 5.
- [x] Exported IPA: `codesign -d --entitlements` on app, `PlugIns/*` AND `Extensions/*` → family-controls true on all 5. (check-release.sh on exported App Store IPA: ok, 5 bundles, 1.1 5.)
- [x] Privacy manifest re-checked (in all 5 bundles; docs updated); nutrition label stays "Data Not Collected".

## Phase completion criteria
F013–F017 COMPLETE with evidence; device checklist (BLOCKERS) run; F018 uploaded.
