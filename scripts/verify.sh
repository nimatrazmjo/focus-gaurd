#!/usr/bin/env bash
# Full verify: generate project, unsigned generic-iOS build of app + embedded extensions,
# simulator unit tests (Shared logic), boundary check.
# Screen Time behaviour itself needs a real device — manual checklist in README.
# Override simulator: SIM_DEST='platform=iOS Simulator,name=iPhone 15' ./scripts/verify.sh
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodegen >/dev/null || { echo "xcodegen missing: brew install xcodegen" >&2; exit 1; }
SIM_DEST="${SIM_DEST:-platform=iOS Simulator,name=iPhone 17 Pro,OS=26.2}"
noise='DVTPlugIn|Referenced from|Expected in|IDESchemeActionsInvocationRecord|^\s*$'

xcodegen generate --quiet
./scripts/check-entitlements.sh
echo "== build (device, unsigned)"
log=build/verify-build.log; mkdir -p build
if ! xcodebuild -project FocusGuard.xcodeproj -scheme FocusGuard \
  -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO build -quiet >"$log" 2>&1; then
  grep -vE "$noise" "$log" | tail -40 >&2; echo "BUILD FAILED (full log: $log)" >&2; exit 1
fi
grep -E 'warning:' "$log" | sort -u || true
echo "** BUILD SUCCEEDED **"

echo "== test (simulator: $SIM_DEST)"
log=build/verify-test.log
if ! xcodebuild -project FocusGuard.xcodeproj -scheme FocusGuard \
  -destination "$SIM_DEST" -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO test >"$log" 2>&1; then
  grep -E "error|failed|FAILED" "$log" | grep -vE "$noise" | tail -40 >&2; echo "TESTS FAILED (full log: $log)" >&2; exit 1
fi
grep -E "Executed [0-9]+ tests" "$log" | tail -1
echo "** TESTS PASSED **"

./scripts/check-architecture.sh
