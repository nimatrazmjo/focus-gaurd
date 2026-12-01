# Loop State

Live state for the maker-checker loop. Overwrite the "Current" block each round; append
finished features to History. A cold agent reads this to know which round it is on. The
active feature also lives in `../CURRENT_TASK.md`; keep them consistent.

**Per lane.** This file is the state of ONE lane's loop. With `MAX_LANES=1` there is one, in
the main tree. In parallel mode each worktree carries its own `loop-state.md` on its branch —
`LANES.md` on `main` is the cross-lane index; this is the lane's own detail. Set `Lane` below.

## Parameters (current feature)
- Lane: single
- Feature: F002 — authorization + onboarding
- REQUIRED_PASSES: 2
- MAX_ROUNDS: 6

## Current
- Round: 3
- consecutivePasses: 0
- Last Maker change: F002 round-3 fixes (3 defects)
- Last Checker verdict: round 2 REVISE 4.0
- Standing defects: none
- Next action: Evaluator round 3

## History
```
(feature id | rounds used | final verdict | date)
F001 | 2 | PASS 4.5 | 2026-11-30
```

## Escalations
```
(date | feature | reason | resolution)
--- none yet ---
```
