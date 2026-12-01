# DATA MODEL

Persisted in App Group `UserDefaults(suiteName: "group.com.nimat.focusguard")` via `AppGroupStore`.

| Key | Type | Invariant |
|---|---|---|
| `selection` | `FamilyActivitySelection` (Codable, opaque tokens) | only source of app/category tokens |
| `webDomains` | `[String]` | normalized hosts, deduped, ≤ 50; absent → defaults (facebook.com, instagram.com, m.facebook.com, fb.com, l.instagram.com); stored empty stays empty. Access via `WebDomainList` |
| `schedule` | `Schedule { startHour, startMinute, endHour, endMinute, isEnabled }` | valid times; start ≠ end; ≥ 15 min window (DeviceActivity limit) |
| `manualBlockActive` | `Bool` | mirrors "Block now" toggle |

Filled incrementally per phase; F001 ships only the skeleton types.
