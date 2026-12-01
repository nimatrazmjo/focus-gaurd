# Loop State

Live state for the maker-checker loop. Overwrite the "Current" block each round; append
finished features to History. A cold agent reads this to know which round it is on. The
active feature also lives in `../CURRENT_TASK.md`; keep them consistent.

**Per lane.** This file is the state of ONE lane's loop. With `MAX_LANES=1` there is one, in
the main tree. In parallel mode each worktree carries its own `loop-state.md` on its branch —
`LANES.md` on `main` is the cross-lane index; this is the lane's own detail. Set `Lane` below.

## Parameters (current feature)
- Lane: single
- Feature: F001 — project foundation
- REQUIRED_PASSES: 2
- MAX_ROUNDS: 6

## Current
- Round: 2
- consecutivePasses: 0
- Last Maker change: F001 project.yml + 4 targets + Shared skeleton + scripts
- Last Checker verdict: round 1 REVISE (3.0) — 9 defects, fixed in round 2; re-evaluating
- Standing defects: none
- Next action: human diff review, then Evaluator pass

## History
```
(feature id | rounds used | final verdict | date)
--- none yet ---
```

## Escalations
```
(date | feature | reason | resolution)
--- none yet ---
```
