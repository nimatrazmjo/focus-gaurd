# Sprint Contract — F017: top apps this week vs last week

Feature: F017 · Phase: 08 · Lane: single · Depends on: F016 (PR #43, stacked) · Date: 2026-12-22

## 0. Lane ownership
single lane. Shared (TopUsage, UsageWindow.dayIndex/todayIndex extracted from UsageComparison,
context id), extension (TopAppsReport, AppName, TopAppsView), Reports host (3rd card), tests + renders.

## 1. Scope & Acceptance Criteria
`phases/PHASE-08-USAGE-INSIGHTS.md` → F017. Map:
- top 5 by this week so far; last week = same weekdays (first day … today's weekday); delta;
  stable ties; limit → TopUsageTests.
- app via `Label(token)` (AppName; device-only) → code + device checklist; renders use strings.
- evidence renders F017/01–03.

## 2. Edge cases
No usage this week (empty), new app (no last week → "new this week"), last week 0 (no delta),
~0% (neutral), future/out-of-window/zero-only apps excluded, ties, limit 0. N/A: network.

## 3. E2E
Renders + PHASE 08 DEVICE CHECKLIST (BLOCKERS, F017 steps).

## 4. Plan
Extract day index (2nd user) → TopUsage + tests → view + scene + AppName → host card → renders → verify.

## 5. Out of scope
Categories / websites lists, per-app drill-down.

## 6. Budget & fit
~8 files, ~300 lines. Day-index extraction: UsageComparison + TopUsage both need midpoint day
bucketing (2 users of one rule → one definition, not a seam).

## 7. Risks
Extension memory walking categories → apps for 14 days (small: app-days, not events). Today is
partial while last week's same weekday is full (stated in the subtitle "So far").
