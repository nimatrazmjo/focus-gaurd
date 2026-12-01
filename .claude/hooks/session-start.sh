#!/usr/bin/env bash
# SessionStart (startup | resume | clear | compact): print harness state into Claude's context,
# so a fresh or compacted session starts from disk, not memory (AGENTS.md rule 1).
# Also records the commit this session started from (stop.sh diffs against it) and turns on
# the harness git hooks.
set -u
input=$(cat)
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0
[ -f .harness/PROJECT_STATE.md ] || exit 0

# Turn on the harness git gates (.harness/githooks) — unless this clone already has hooks
# (core.hooksPath, or any non-sample hook in .git/hooks: pre-commit framework, lefthook, a
# secret scanner, …). Displacing those would silently disable them; report instead.
hooks_dir=$(git rev-parse --git-path hooks)
own_hooks=$(find "$hooks_dir" -maxdepth 1 -type f ! -name '*.sample' 2>/dev/null | head -n 1)
gates_note=""
hooks_path=$(git config core.hooksPath)
# Same gates under another spelling (absolute, symlinked) count as on.
[ -n "$hooks_path" ] && [ "$(cd "$hooks_path" 2>/dev/null && pwd -P)" = "$(pwd -P)/.harness/githooks" ] && hooks_path=.harness/githooks
if [ -d .harness/githooks ] && [ -n "$hooks_path" ] && [ "$hooks_path" != .harness/githooks ]; then
  gates_note="Git gates OFF: core.hooksPath is $hooks_path — call .harness/githooks/pre-commit and pre-push from those hooks (HARNESS-BOOTSTRAP.md → Preconditions)."
elif [ -d .harness/githooks ] && [ -z "$hooks_path" ]; then
  if [ -n "$own_hooks" ]; then
    gates_note="Git gates OFF: this clone has its own hooks in $hooks_dir — call .harness/githooks/pre-commit and pre-push from them (HARNESS-BOOTSTRAP.md → Preconditions)."
  else
    chmod +x .harness/githooks/* 2>/dev/null
    git config core.hooksPath .harness/githooks
  fi
fi

source=$(printf '%s' "$input" | jq -r '.source // "startup"' 2>/dev/null || echo startup)
state_dir="$(git rev-parse --git-dir)/harness"
mkdir -p "$state_dir"
# resume/compact continue the same session: keep its original base.
if [ "$source" = startup ] || [ "$source" = clear ] || [ ! -s "$state_dir/base" ]; then
  git rev-parse HEAD 2>/dev/null > "$state_dir/base" || : > "$state_dir/base"
fi

{
  echo "## Harness state (injected from .harness/ at $source)"
  awk '/^## Where we are/{f=1} /^## Lanes/{f=0} f' .harness/PROJECT_STATE.md
  awk '/^## Next step/{f=1} /^## Open blockers/{f=0} f' .harness/PROJECT_STATE.md
  echo "### CURRENT_TASK.md (head)"
  sed -n '1,25p' .harness/CURRENT_TASK.md
  echo "### git"
  echo "branch $(git branch --show-current 2>/dev/null), $(git status --porcelain | wc -l | tr -d ' ') uncommitted path(s)"
  [ -n "$gates_note" ] && echo "$gates_note"
  echo "Contract: .harness/AGENTS.md. Full init + repair: /harness-start."
} | head -n 60
exit 0
