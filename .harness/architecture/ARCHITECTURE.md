# ARCHITECTURE

Archetype: **D-ish single-artifact app** (one iOS app bundle + 3 app extensions), no server.

## Targets (all generated from `/project.yml` by XcodeGen — never hand-edit the pbxproj)
| Target | Type | Sources | Extension point |
|---|---|---|---|
| FocusGuard | application | `FocusGuard/`, `Shared/` | — |
| DeviceActivityMonitorExtension | app-extension | `DeviceActivityMonitorExtension/`, `Shared/` | `com.apple.deviceactivity.monitor-extension` |
| ShieldConfigurationExtension | app-extension | `ShieldConfigurationExtension/`, `Shared/` | `com.apple.ManagedSettingsUI.shield-configuration-service` |
| ShieldActionExtension | app-extension | `ShieldActionExtension/`, `Shared/` | `com.apple.ManagedSettings.shield-action-service` |

Every target: entitlements `com.apple.developer.family-controls` + App Group
`group.com.nimat.focusguard`. Bundle id root `com.nimat.focusguard` lives once in `project.yml`
(`settings.base` var `BUNDLE_ID_ROOT`).

## Layers (import direction →)
```
FocusGuard/Views  ->  FocusGuard/ViewModels  ->  Shared (core)  ->  Apple frameworks
Extensions        ->  Shared (core)
```
- **Shared/** is the core: `AppGroupStore` (Codable read/write in App Group UserDefaults),
  `BlockManager` (apply/clear `ManagedSettingsStore(named: .focus)`), `Schedule` model,
  `ManagedSettingsStore.Name.focus` + `DeviceActivityName` extensions, `Log`. No UI frameworks.
- Extensions are thin adapters over Shared; tight memory → no SwiftUI, no heavy work.
- Views are dumb; state + side effects in `ObservableObject` view models.

## Runtime topology
All on-device. State crosses process boundaries ONLY via the App Group (UserDefaults suite).
The system invokes extensions; the app never calls them directly.
