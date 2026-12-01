---
paths:
  - ".harness/**"
---

# Editing .harness/

- **Machinery** — the rules. Never edit them to make a check pass; change them only on a
  `chore/harness-<slug>` branch. On feature/lane branches the PreToolUse hook blocks it and
  names the file.
- **Tracking** — update every session (`AGENTS.md` → Session-completion protocol):
  `PROJECT_STATE`, `CURRENT_TASK`, `ROADMAP` + `phases/`, `CHANGELOG`, `DECISIONS`, `BLOCKERS`,
  `LANES`, `loops/loop-state.md`.
- Statuses: only `NOT STARTED` · `IN PROGRESS` · `BLOCKED` · `IN REVIEW` · `COMPLETE` ·
  `DEPRECATED`.
- `COMPLETE` needs a CHANGELOG entry with an `Evidence:` line (Stop hook) and check-architecture
  green (PreToolUse hook).
