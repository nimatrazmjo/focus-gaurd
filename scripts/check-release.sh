#!/usr/bin/env bash
# Release gate for an exported, signed build: scripts/check-release.sh <FocusGuard.ipa|FocusGuard.app>
# Checks the app + every PlugIns/*.appex + Extensions/*.appex (5 bundles):
#   signed entitlements: family-controls true; App Group on all but the usage report (none);
#   PrivacyInfo.xcprivacy: no tracking, no collected data; one version/build across bundles.
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 <FocusGuard.ipa|FocusGuard.app>" >&2; exit 2; }
in=$1
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
if [[ "$in" == *.ipa ]]; then
  unzip -q "$in" -d "$tmp"
  app=$(find "$tmp/Payload" -maxdepth 1 -name "*.app" | head -1)
else
  app=$in
fi
[ -d "$app" ] || { echo "release: no .app in $in" >&2; exit 1; }
cd "$(dirname "$0")/.."
group=$(sed -nE 's/.*static let groupID = "([^"]+)".*/\1/p' Shared/AppGroupStore.swift)

bundles=("$app")
while IFS= read -r b; do bundles+=("$b"); done < <(find "$app/PlugIns" "$app/Extensions" -maxdepth 1 -name "*.appex" 2>/dev/null | sort)
fail=0; versions=()
[ ${#bundles[@]} -eq 5 ] || { echo "release: ${#bundles[@]} bundles (want 5: app + 3 PlugIns + 1 Extensions)" >&2; fail=1; }
for b in "${bundles[@]}"; do
  name=$(basename "$b")
  codesign -d --entitlements :- "$b" >"$tmp/ent.plist" 2>/dev/null || true
  [ -s "$tmp/ent.plist" ] || { echo "release: $name not signed / no entitlements" >&2; fail=1; continue; }
  want_group=$group; [ "$name" = UsageReportExtension.appex ] && want_group=absent
  out=$(python3 -I - "$b" "$want_group" "$tmp/ent.plist" 2>&1 <<'PY' || true
import plistlib, sys, os
b, want = sys.argv[1], sys.argv[2]
ent = plistlib.load(open(sys.argv[3], "rb"))
errs = []
if ent.get("com.apple.developer.family-controls") is not True:
    errs.append("family-controls not true")
groups = ent.get("com.apple.security.application-groups") or []
if want == "absent":
    if groups: errs.append(f"must have no App Group, has {groups}")
elif want not in groups:
    errs.append(f"App Group {want} missing ({groups})")
p = os.path.join(b, "PrivacyInfo.xcprivacy")
if not os.path.exists(p):
    errs.append("PrivacyInfo.xcprivacy missing")
else:
    priv = plistlib.load(open(p, "rb"))
    if priv.get("NSPrivacyTracking") is not False: errs.append("privacy: tracking not false")
    if priv.get("NSPrivacyCollectedDataTypes"): errs.append("privacy: collects data")
info = plistlib.load(open(os.path.join(b, "Info.plist"), "rb"))
print("VERSION", info.get("CFBundleShortVersionString"), info.get("CFBundleVersion"))
for e in errs: print("ERR", e)
PY
)
  while read -r kind rest; do
    case $kind in
      VERSION) versions+=("$rest") ;;
      ERR) echo "release: $name: $rest" >&2; fail=1 ;;
      *) echo "release: $name: $kind $rest" >&2; fail=1 ;;
    esac
  done <<<"$out"
done
uniq=$(printf '%s\n' "${versions[@]+"${versions[@]}"}" | sort -u)
[ "$(printf '%s\n' "$uniq" | grep -c .)" -eq 1 ] || { echo "release: versions differ: $(echo $uniq)" >&2; fail=1; }
[ $fail -eq 0 ] && echo "release: ok (${#bundles[@]} bundles, version $uniq)"
exit $fail
