# API SURFACE

N/A — no served API. Internal contracts that cross process boundaries:
- App Group keys (`DATA_MODEL.md`) — read by app + all extensions.
- `DeviceActivityName` values + `ManagedSettingsStore.Name.focus` — shared by app + monitor ext.
