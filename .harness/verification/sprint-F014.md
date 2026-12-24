# Sprint Contract — F014: report extension target + usage screen

Feature: F014 · Phase: 08 · Lane: single · Depends on: F013 (PR #39, stacked) · Date: 2026-12-20

## 0. Lane ownership
single lane. Written BEFORE code. project.yml (new target, test sources), new UsageReportExtension/,
FocusGuard/Reports/, FocusGuard/Views (UsageSection, HomeView, RootView), FocusGuardApp, Shared/Log,
scripts/check-architecture.sh + check-entitlements.sh, README, EvidenceRenderTests.

## 1. Scope & Acceptance Criteria
`phases/PHASE-08-USAGE-INSIGHTS.md` → F014. Map:
- target/type/bundle/point/embed → `xcodegen generate` + verify build; inspect built
  `FocusGuard.app/Extensions/UsageReportExtension.appex/Info.plist`.
- no App Group → check-entitlements (asserts absent).
- rules 2/3/4/7 → check-architecture clean + one planted-violation run (exit 1).
- Home row + Usage screen → EvidenceRenderTests F014 renders; report itself device-only.
- Views never import DeviceActivity → rule 4 (report injected as AnyView from FocusGuardApp).
- README → bundle id table + 5 distribution requests.

## 2. Edge cases
Blank/slow first report (spinner behind, fixed height); stale report (refreshKey on foreground +
NSCalendarDayChanged); no data (empty state in extension view); auth revoked (RootView hides Home).
N/A: network (forbidden by rule 7), persistence.

## 3. E2E
Evidence renders (simulator) + PHASE 08 DEVICE CHECKLIST in BLOCKERS (report is blank in the
simulator; no XCUITest in repo — DECISIONS 2026-12-01 practice).

## 4. Plan
project.yml target → extension scene + summary view → Reports host → Views injection → scripts →
README → renders → verify.

## 5. Out of scope
The chart (F015), hourly (F016), top apps (F017), release (F018).

## 6. Budget & fit
~12 files, ~300 lines. AnyView injection (one call site) instead of generic Views — no seam.

## 7. Risks
Report extension debugging device-only; distribution entitlement for .usagereport (BLOCKERS).
