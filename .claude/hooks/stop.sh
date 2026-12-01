#!/usr/bin/env bash
# Stop gate: AGENTS.md session-completion protocol (rule 8) + "no victory without evidence"
# (rule 3). Exit 2 blocks the stop; stderr tells Claude exactly what is missing.
# One nudge per stop: if Claude is already continuing because of this hook, let it stop.
set -u
input=$(cat)
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = true ] && exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0
[ -f .harness/PROJECT_STATE.md ] || exit 0

base=$(cat "$(git rev-parse --git-dir)/harness/base" 2>/dev/null || true)
[ -n "$base" ] || base=$(git rev-parse HEAD 2>/dev/null) || exit 0   # no commits yet: nothing to diff

# Everything that differs from the session's start: commits since base, uncommitted, untracked.
changed=$( { git diff --name-only "$base" 2>/dev/null; git ls-files --others --exclude-standard; } | sort -u)
problems=""

# ROADMAP items, one "<FID> <STATUS>" line each. An item is its "- [ ]" line plus indented
# continuation lines; its status is the last status word in it (items wrap, so never grep lines).
items() {
  awk 'function out() {
         if (it != "" && match(it, /F[0-9][0-9][0-9]+/)) {
           id = substr(it, RSTART, RLENGTH); st = ""; s = it
           while (match(s, /NOT STARTED|IN PROGRESS|BLOCKED|IN REVIEW|COMPLETE|DEPRECATED/)) {
             st = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH) }
           print id, st }
         it = "" }
       /^[[:space:]]*- \[[ xX]\]/ { out(); it = $0; next }
       /^[[:space:]]+[^[:space:]]/ && it != "" { it = it " " $0; next }
       { out() }
       END { out() }'
}
now=$(items < .harness/ROADMAP.md 2>/dev/null)

# 1. Code changed this session for an in-progress feature, but the tracking files didn't.
code_changed=$(printf '%s\n' "$changed" | grep -v -e '^\.harness/' -e '^\.claude/' -e '^$' || true)
if [ -n "$code_changed" ] && printf '%s\n' "$now" | grep -q ' IN PROGRESS$'; then
  stale=""
  for f in PROJECT_STATE.md CURRENT_TASK.md CHANGELOG.md; do
    printf '%s\n' "$changed" | grep -qx ".harness/$f" || stale="$stale .harness/$f"
  done
  if [ -n "$stale" ]; then
    problems="${problems}- Code changed this session but not updated:${stale}. Run AGENTS.md → Session-completion protocol.
"
  fi
fi

# 2. A feature newly COMPLETE (vs. the session's base) needs a CHANGELOG entry with Evidence:.
was=$(git show "$base:.harness/ROADMAP.md" 2>/dev/null | items | awk '$2 == "COMPLETE" {print $1}')
for fid in $(printf '%s\n' "$now" | awk '$2 == "COMPLETE" {print $1}'); do
  printf '%s\n' "$was" | grep -qx "$fid" && continue
  if ! awk -v id="$fid" '/^## /{e=(index($0, id) && index($0, "COMPLETE"))} e && /^Evidence:/{ok=1} END{exit !ok}' .harness/CHANGELOG.md; then
    problems="${problems}- $fid is marked COMPLETE in ROADMAP.md but .harness/CHANGELOG.md has no '## … $fid … COMPLETE' entry with an Evidence: line (verification/acceptance-evidence.md).
"
  fi
done

[ -z "$problems" ] && exit 0
printf 'harness: not ready to stop.\n%s' "$problems" >&2
exit 2
