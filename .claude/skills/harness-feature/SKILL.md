---
name: harness-feature
description: Use when starting, planning, or continuing the harness's active feature (the F0xx id in .harness/CURRENT_TASK.md) — sprint contract first, then implement, then harness-verify. Not for editing harness machinery.
allowed-tools: Read, Grep, Glob, Bash(git status *), Bash(git diff *), Bash(git switch *)
effort: high
---

# Harness feature — contract → implement → verify

Work only the feature in `.harness/CURRENT_TASK.md` (rule 2), on `feat/<FID>` or your lane's
branch.

## 1. Contract (Planner), in plan mode
No signed contract for this FID yet: in plan mode, fill `.harness/verification/sprint-contract.md`
from the phase file (vague acceptance → the interview pattern it describes). The contract is the
plan; once approved, write it to disk.

## 2. Implement (Maker)
Follow AGENTS.md rules 6 + 9 and `rules/conventions.md` → Readability & fit. Write the edge/error
and e2e tests the contract names. Over the §6 budget: write the reason in §6 before continuing.
Don't grade your own work.

## 3. Verify
Run `/harness-verify`. REVISE: fix the listed defects and repeat, up to MAX_ROUNDS
(`loops/loop-state.md`). PASS: ask the user to run `/harness-record`.
