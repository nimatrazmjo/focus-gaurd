#!/usr/bin/env bash
# Enforces .harness/rules/layer-boundaries.md. Exit 0 = clean, 1 = violations listed.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
v() { echo "VIOLATION rule $1: $2" >&2; fail=1; }

# 1. Shared imports only allowed frameworks
while IFS=: read -r f _ line; do
  mod=$(echo "$line" | sed -E 's/^[[:space:]]*(@[a-zA-Z_]+[[:space:]]+)*import[[:space:]]+([A-Za-z_]+).*/\2/')
  case "$mod" in Foundation|FamilyControls|ManagedSettings|DeviceActivity|os) ;; *) v 1 "$f imports $mod";; esac
done < <(grep -rnE '^[[:space:]]*(@[a-zA-Z_]+[[:space:]]+)*import[[:space:]]' Shared --include='*.swift')

# 2. Extensions: no SwiftUI; UIKit/ManagedSettingsUI only in ShieldConfigurationExtension
for d in DeviceActivityMonitorExtension ShieldConfigurationExtension ShieldActionExtension; do
  grep -rlE '^[[:space:]]*import[[:space:]]+SwiftUI' "$d" --include='*.swift' 2>/dev/null | while read -r f; do echo "VIOLATION rule 2: $f imports SwiftUI" >&2; echo x; done | grep -q x && fail=1
  if [ "$d" != ShieldConfigurationExtension ]; then
    grep -rlE '^[[:space:]]*import[[:space:]]+(UIKit|ManagedSettingsUI)' "$d" --include='*.swift' 2>/dev/null | grep -q . && v 2 "$d imports UIKit/ManagedSettingsUI"
  fi
done

# 3. Extension targets never compile FocusGuard/ sources
awk '/^  [A-Za-z]+:$/{t=$1} /sources:/{print t, $0}' project.yml | grep -v '^FocusGuard:' | grep -E '\bFocusGuard\b' && v 3 "extension target sources include FocusGuard/"

# 4. Views never import ManagedSettings / DeviceActivity
[ -d FocusGuard/Views ] && grep -rlE '^[[:space:]]*import[[:space:]]+(ManagedSettings|DeviceActivity)\b' FocusGuard/Views --include='*.swift' | while read -r f; do echo "VIOLATION rule 4: $f" >&2; echo x; done | grep -q x && fail=1

# 5. Only AppGroupStore declares `static let shared`
grep -rln 'static let shared' --include='*.swift' FocusGuard Shared DeviceActivityMonitorExtension ShieldConfigurationExtension ShieldActionExtension | grep -v '^Shared/AppGroupStore.swift$' | while read -r f; do echo "VIOLATION rule 5: $f" >&2; echo x; done | grep -q x && fail=1

# 6. App Group id only in AppGroupStore.swift (Swift; tests may assert it)
grep -rln 'group.com.nimat.focusguard' --include='*.swift' . | grep -vE '^./(Shared/AppGroupStore.swift|FocusGuardTests/)' | while read -r f; do echo "VIOLATION rule 6: $f" >&2; echo x; done | grep -q x && fail=1

[ $fail -eq 0 ] && echo "check-architecture: clean"
exit $fail
