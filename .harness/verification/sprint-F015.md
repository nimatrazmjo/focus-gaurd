# Sprint Contract — F015: week comparison chart

Feature: F015 · Phase: 08 · Lane: single · Depends on: F014 (PR #41, stacked) · Date: 2026-12-20

## 0. Lane ownership
single lane. UsageReportExtension/Views/WeekComparisonView.swift, Shared/UsageComparison.swift
(completed-average fallback), tests + EvidenceRenderTests.

## 1. Scope & Acceptance Criteria
`phases/PHASE-08-USAGE-INSIGHTS.md` → F015. Map:
- grouped bars, today lighter, future empty, dashed avg rule, hour axis → renders 01–06.
- headline avg + ↑/↓ % like-for-like + today line → renders 01/02/05/06; no-pair fallback
  (`thisWeekCompletedAverage`) → UsageComparisonTests.testCompletedAverageWithoutLastWeek + render 04;
  first day → render 03.
- empty state → render 07. VoiceOver → per-mark accessibilityLabel/Value + combined headline (code).

## 2. Edge cases
Full / partial / first-day / no last week / >12 h / minutes-only / empty. Down = green (less
screen time is the goal), up = orange. N/A: network, persistence.

## 3. E2E
Evidence renders (simulator) + PHASE 08 DEVICE CHECKLIST (BLOCKERS).

## 4. Plan
Fallback avg → chart + headline → renders → verify.

## 5. Out of scope
Hourly (F016), top apps (F017), interactive selection (iOS 17 chartXSelection).

## 6. Budget & fit
1 view file (~150 lines), 1 Shared property, 1 test, 1 render test.

## 7. Risks
Extension memory: configuration is 7 days × 2 values (tiny).
