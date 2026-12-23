# Sprint Contract — F013: pure usage core

Feature: F013 · Phase: 08 · Lane: single · Depends on: F012 (waived, DECISIONS 2026-12-20) · Date: 2026-12-20

## 0. Lane ownership
single lane. Written BEFORE code. New Shared files only (UsageWindow, UsageComparison,
UsageFormat, UsageReportContextID) + tests. No UI, no project.yml target changes.

## 1. Scope & Acceptance Criteria
`phases/PHASE-08-USAGE-INSIGHTS.md` → F013. Map:
- window + filter → UsageWindowTests (firstWeekday 1/2, same-day stability, midnight, DST, year boundary).
- weekday pairs, nil vs 0, today/future, averages, delta → UsageComparisonTests.
- midpoint bucketing, out-of-window, summing → UsageComparisonTests.
- formatting → UsageFormatTests. Context ids → UsageReportContextIDTests.

## 2. Edge cases
Empty input; first day of week (only today); full last week + empty this week; last week 0 →
delta nil; DST 23 h/25 h days (America/New_York 2026-03-08, 2026-11-01); time-zone shift of a
segment; two data sets summed; out-of-window segment; >24 h garbage clamps not needed (system data).
N/A: network, persistence, auth.

## 3. E2E
N/A — not user-facing (pure logic; UI arrives in F014/F015).

## 4. Plan
UsageWindow → UsageComparison → UsageFormat → UsageReportContextID → tests → verify.

## 5. Out of scope
Extension target, views, hourly/top-apps logic (F016/F017).

## 6. Budget & fit
4 Shared files (~200 lines) + 4 test files (~300 lines). Input is a plain `[DayUsage]`
(not DeviceActivity types) so tests can build fixtures.

## 7. Risks
DeviceActivityFilter equality is the only check on the filter (no getters for Devices model set).
