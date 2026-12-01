#!/usr/bin/env bash
# Render view-state PNGs into .harness/evidence/<FID>/ via the simulator test bundle.
# Usage: ./scripts/render-evidence.sh F002
set -euo pipefail
cd "$(dirname "$0")/.."
fid="${1:?usage: render-evidence.sh <FID>}"
out="$PWD/.harness/evidence/$fid"
SIM_DEST="${SIM_DEST:-platform=iOS Simulator,name=iPhone 17 Pro,OS=26.2}"
xcodegen generate --quiet
TEST_RUNNER_RENDER_EVIDENCE_DIR="$out" xcodebuild -project FocusGuard.xcodeproj -scheme FocusGuard \
  -destination "$SIM_DEST" -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO \
  -only-testing:FocusGuardTests/EvidenceRenderTests test >build/render-evidence.log 2>&1 \
  || { grep -E 'error|failed' build/render-evidence.log | tail -20 >&2; exit 1; }
ls "$out"
