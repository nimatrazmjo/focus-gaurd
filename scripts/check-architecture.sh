#!/usr/bin/env bash
# Enforces .harness/rules/layer-boundaries.md. Exit 0 = clean, 1 = violations (on stderr).
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodegen >/dev/null || { echo "xcodegen missing: brew install xcodegen" >&2; exit 1; }
spec=$(xcodegen dump --type json)
python3 -I - "$spec" <<'PY'
import json, os, re, sys

IMPORT = re.compile(r'(?:^|;)\s*(?:@\w+(?:\([^)]*\))?\s+)*import\s+(?:(?:struct|class|enum|protocol|func|var|let|typealias)\s+)?([A-Za-z_]\w*)', re.M)
SINGLETON = re.compile(r'\bstatic\s+(?:let|var)\s+shared\b')
GROUP_ID = 'group.com.nimat.focusguard'
EXTENSIONS = ['DeviceActivityMonitorExtension', 'ShieldConfigurationExtension', 'ShieldActionExtension']

violations = []
def v(rule, msg): violations.append(f'VIOLATION rule {rule}: {msg}')

def swift_files(d='.'):
    for root, dirs, files in os.walk(d):
        dirs[:] = [x for x in dirs if x not in ('.git', 'build', '.claude') and not x.endswith('.xcodeproj')]
        for f in files:
            if f.endswith('.swift'):
                p = os.path.relpath(os.path.join(root, f))
                yield p, open(p, encoding='utf-8').read()

def imports(text): return set(IMPORT.findall(text))

# 1. Shared imports only allowed frameworks
allowed = {'Foundation', 'FamilyControls', 'ManagedSettings', 'DeviceActivity', 'os'}
for p, t in swift_files('Shared'):
    for m in sorted(imports(t) - allowed): v(1, f'{p} imports {m}')

# 2. Extensions: no SwiftUI; UIKit/ManagedSettingsUI only in ShieldConfigurationExtension
for d in EXTENSIONS:
    banned = {'SwiftUI'} | (set() if d == 'ShieldConfigurationExtension' else {'UIKit', 'ManagedSettingsUI'})
    for p, t in swift_files(d):
        for m in sorted(imports(t) & banned): v(2, f'{p} imports {m}')

# 3. Extension targets compile only their own dir + Shared
targets = json.loads(sys.argv[1]).get('targets', {})
for name in EXTENSIONS:
    if name not in targets: v(3, f'target {name} missing from project.yml'); continue
    srcs = targets[name].get('sources', [])
    paths = {(s['path'] if isinstance(s, dict) else s).rstrip('/') for s in srcs}
    if paths != {name, 'Shared'}: v(3, f'{name} sources {sorted(paths)} != [{name}, Shared]')

# 4. Views never import ManagedSettings / DeviceActivity
for p, t in swift_files('FocusGuard/Views'):
    for m in sorted(imports(t) & {'ManagedSettings', 'DeviceActivity'}): v(4, f'{p} imports {m}')

# 5. Only AppGroupStore declares a `shared` singleton
if True:
    for p, t in swift_files():
        if SINGLETON.search(t) and p != 'Shared/AppGroupStore.swift': v(5, f'{p} declares static shared')

# 6. App Group id literal only in AppGroupStore.swift (non-test Swift)
if True:
    for p, t in swift_files():
        if p.startswith('FocusGuardTests/'): continue
        if GROUP_ID in t and p != 'Shared/AppGroupStore.swift': v(6, f'{p} contains {GROUP_ID}')

if violations:
    print('\n'.join(violations), file=sys.stderr); sys.exit(1)
print('check-architecture: clean')
PY
