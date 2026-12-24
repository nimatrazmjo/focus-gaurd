# Sprint Contract — F016: today by hour

Feature: F016 · Phase: 08 · Lane: single · Depends on: F015 (PR #42, stacked) · Date: 2026-12-22

## 0. Lane ownership
single lane. Shared (UsageWindow.todayInterval/todayFilter, UsageHours, context id), extension
(TodayHourlyReport scene, TodayHourlyView), FocusGuard/Reports host (2 cards), UsageSection
(panel no longer frames), tests + renders.

## 1. Scope & Acceptance Criteria
`phases/PHASE-08-USAGE-INSIGHTS.md` → F016. Map:
- todayFilter → UsageHoursTests.testTodayFilter (shape + day-stable).
- 24 bars, current hour lighter, future empty, nil≠0, other days ignored, peak, fall-back hour
  summed → UsageHoursTests.
- empty state + chart → renders F016/01–05.

## 2. Edge cases
Empty day, early morning, late evening, 25 h fall-back day (repeated hour summed), 23 h day
(one empty hour), ties for busiest hour (earliest), other days' segments. N/A: network.

## 3. E2E
Renders + PHASE 08 DEVICE CHECKLIST (BLOCKERS).

## 4. Plan
Shared → tests → scene + view → host cards → renders → verify.

## 5. Out of scope
Top apps (F017); hour selection (iOS 17).

## 6. Budget & fit
~6 files, ~250 lines planned; actual 10 files +281/−24 (prod 190, tests ~110): the host had to
become two framed cards, which moved the spinner/frame out of `UsagePanel` (Views) and touched
the F014 render. Two report scenes share the sample-collecting loop (2 copies; rule of three).

## 7. Risks
Two remote reports on one screen: double extension work (each tiny).
