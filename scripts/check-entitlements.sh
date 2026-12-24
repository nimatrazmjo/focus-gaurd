#!/usr/bin/env bash
# Every target's entitlements must grant Family Controls + the App Group that
# Shared/AppGroupStore.swift uses (except the usage report: no App Group). Run after `xcodegen generate` (it rewrites these files).
set -euo pipefail
cd "$(dirname "$0")/.."
group=$(sed -nE 's/.*static let groupID = "([^"]+)".*/\1/p' Shared/AppGroupStore.swift)
[ -n "$group" ] || { echo "entitlements: groupID not found in AppGroupStore.swift" >&2; exit 1; }
fail=0
for f in FocusGuard/FocusGuard.entitlements \
         DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.entitlements \
         ShieldConfigurationExtension/ShieldConfigurationExtension.entitlements \
         ShieldActionExtension/ShieldActionExtension.entitlements; do
  read -r fc ag < <(python3 -I -c 'import plistlib,sys
d=plistlib.load(open(sys.argv[1],"rb"))
print(str(d.get("com.apple.developer.family-controls")).lower(), (d.get("com.apple.security.application-groups") or ["missing"])[0])' "$f")
  [ "$fc" = true ] || { echo "entitlements: $f family-controls=$fc" >&2; fail=1; }
  [ "$ag" = "$group" ] || { echo "entitlements: $f app-group=$ag (want $group)" >&2; fail=1; }
done
# Usage report extension: Family Controls only, NO App Group (usage data stays in its process).
f=UsageReportExtension/UsageReportExtension.entitlements
read -r fc ag < <(python3 -I -c 'import plistlib,sys
d=plistlib.load(open(sys.argv[1],"rb"))
print(str(d.get("com.apple.developer.family-controls")).lower(), "present" if "com.apple.security.application-groups" in d else "absent")' "$f")
[ "$fc" = true ] || { echo "entitlements: $f family-controls=$fc" >&2; fail=1; }
[ "$ag" = absent ] || { echo "entitlements: $f must not have an App Group" >&2; fail=1; }
[ $fail -eq 0 ] && echo "entitlements: ok ($group)"
exit $fail
