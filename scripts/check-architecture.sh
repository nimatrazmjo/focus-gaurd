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
EXTENSIONS = ['DeviceActivityMonitorExtension', 'ShieldConfigurationExtension', 'ShieldActionExtension', 'UsageReportExtension']
REPORT = 'UsageReportExtension'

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

# 2. Extensions: no SwiftUI; UIKit/ManagedSettingsUI only in ShieldConfigurationExtension.
#    The report extension must use SwiftUI: it gets an allow-list instead.
report_allowed = {'Foundation', 'SwiftUI', 'Charts', 'DeviceActivity', 'ExtensionKit', 'FamilyControls', 'ManagedSettings', 'os'}
for p, t in swift_files(REPORT):
    for m in sorted(imports(t) - report_allowed): v(2, f'{p} imports {m}')
for d in EXTENSIONS:
    if d == REPORT: continue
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

# 4. Views never import ManagedSettings / DeviceActivity; Reports only SwiftUI + DeviceActivity
#    (+ Foundation/os) and never the blocking machinery.
for p, t in swift_files('FocusGuard/Views'):
    for m in sorted(imports(t) & {'ManagedSettings', 'DeviceActivity'}): v(4, f'{p} imports {m}')
for p, t in swift_files('FocusGuard/Reports'):
    for m in sorted(imports(t) - {'SwiftUI', 'DeviceActivity', 'Foundation', 'os'}): v(4, f'{p} imports {m}')
    for name in ('AppGroupStore', 'BlockManager', 'ManagedSettingsStore'):
        if re.search(rf'\b{name}\b', t): v(4, f'{p} references {name}')

# 5. Only AppGroupStore declares a `shared` singleton
if True:
    for p, t in swift_files():
        if SINGLETON.search(t) and p != 'Shared/AppGroupStore.swift': v(5, f'{p} declares static shared')

# 6. App Group id literal only in AppGroupStore.swift (non-test Swift)
if True:
    for p, t in swift_files():
        if p.startswith('FocusGuardTests/'): continue
        if GROUP_ID in t and p != 'Shared/AppGroupStore.swift': v(6, f'{p} contains {GROUP_ID}')

# 7. Report extension never persists or sends usage data; Charts only there
for p, t in swift_files(REPORT):
    for name in ('AppGroupStore', 'UserDefaults', 'URLSession', 'FileManager'):
        if re.search(rf'\b{name}\b', t): v(7, f'{p} references {name}')
for p, t in swift_files():
    if p.startswith(REPORT + '/') or p.startswith('FocusGuardTests/'): continue
    if 'Charts' in imports(t): v(7, f'{p} imports Charts')
ent = targets.get(REPORT, {}).get('entitlements', {}).get('properties', {})
if 'com.apple.security.application-groups' in ent: v(7, f'{REPORT} entitlements carry an App Group')

if violations:
    print('\n'.join(violations), file=sys.stderr); sys.exit(1)
print('check-architecture: clean')
PY
