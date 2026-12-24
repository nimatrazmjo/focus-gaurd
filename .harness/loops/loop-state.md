# Loop State

Live state for the maker-checker loop. Overwrite the "Current" block each round; append
finished features to History. A cold agent reads this to know which round it is on. The
active feature also lives in `../CURRENT_TASK.md`; keep them consistent.

**Per lane.** This file is the state of ONE lane's loop. With `MAX_LANES=1` there is one, in
the main tree. In parallel mode each worktree carries its own `loop-state.md` on its branch —
`LANES.md` on `main` is the cross-lane index; this is the lane's own detail. Set `Lane` below.

## Parameters (current feature)
- Lane: single
- Feature: F012 — commitment lock (close-out)
- REQUIRED_PASSES: 2
- MAX_ROUNDS: 6

## Current
- Round: 1
- consecutivePasses: 0
- Last Maker change: stale lock errors + mid-lock start guard, budget note, renders (feat/F012-closeout, 2026-12-24)
- Last Checker verdict: REVISE 3.3 (F012 round 1)
- Standing defects: no device proof of auto-unlock with app closed, escape hatches, or smoke test
- Next action: F012 device checklist (human, BLOCKERS), then Evaluator round 2

## History
```
(feature id | rounds used | final verdict | date)
F001 | 2 | PASS 4.5 | 2026-11-30
F002 | 3 | PASS 4.0 | 2026-12-01
F003 | 2 | PASS 4.2 | 2026-12-01
F004 | 1 | PASS 4.3 | 2026-12-01
F005 | 1 | PASS 4.2 | 2026-12-01
F006 | 2 | PASS 4.7 | 2026-12-01
F007 | 1 | PASS 4.5 | 2026-12-01
F008 | 1 | PASS 4.5 | 2026-12-01
F009 | 2 | PASS 4.7 | 2026-12-01
F010 | 2 | PASS 4.3 | 2026-12-01
F011 | 2 | PASS 4.7 | 2026-12-01
```

## Escalations
```
(date | feature | reason | resolution)
--- none yet ---
```
