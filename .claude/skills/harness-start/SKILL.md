---
name: harness-start
description: Use at the start of a session in a repo with a .harness/ folder, after /clear, or when asked to resume, re-check, or repair harness state. Finishes the read order, runs init, and routes abnormal start states to failure-modes.
allowed-tools: Read, Grep, Glob, Bash(git status *), Bash(git log *), Bash(git branch *), Bash(./scripts/init.sh)
effort: low
---

# Harness start

1. Do `.harness/SESSION-CHECKLIST.md` → "On session start". The SessionStart hook already
   printed PROJECT_STATE + CURRENT_TASK; read the rest. No `init` yet? Say so and run the
   "Test (full suite)" command instead.
2. Check `state/clean-state-checklist.md` → "Before starting work". Anything fails → follow
   `loops/failure-modes.md` → "At session start" before any feature work.
3. Report in at most five lines: feature, exact next step, baseline green/red, what you repaired.
