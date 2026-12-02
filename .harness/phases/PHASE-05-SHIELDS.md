# Phase 05 — Shield extensions

## F007 — custom shield configuration
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F005

### Acceptance criteria
- [x] ShieldConfigurationExtension overrides all 4 data-source methods (app, app-in-category, web, web-in-category).
- [x] Custom title naming the app/site ("Instagram is blocked"; fallback "This app/website is blocked"), subtitle, icon (`shield.lefthalf.filled`, red), dark background, primary button "Close".
- [x] No secondary / unlock button.
- [x] Text logic in Shared `ShieldContent` (pure, unit-tested); extension is a thin UIKit adapter, no SwiftUI (boundary rule 2).
- [ ] Device: shield appears with this design on FB/IG and on a website **selected in the picker** (typed-list domains are blocked by the web filter and show Safari's own "Restricted" page, not this shield); long names truncate cleanly. (BLOCKERS)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`; ShieldContentTests. No screenshot: the shield is system-rendered UI, only visible on device.

## F008 — shield action (Close)
**Status**: COMPLETE
**Depends on**: F005

### Acceptance criteria
- [x] ShieldActionExtension overrides all 3 `handle(action:for:completionHandler:)` (app, category, web token).
- [x] Primary ("Close") → `.close`; secondary → `.none` (no unlock); never `.defer` (ShieldActionPolicyTests).
- [ ] iOS 26.4 submenu actions → `.none`: code + weak-linked symbols verified by Evaluator; test skips on installed runtimes (≤26.2) → deferred to device checklist (BLOCKERS).
- [x] Policy in Shared `ShieldActionPolicy` (unit-tested, exhaustive switch + `@unknown default`); extension calls completionHandler exactly once and logs (category `shield`).
- [ ] Device: tapping Close on the FB/IG shield returns to the Home Screen; app stays blocked on reopen. (BLOCKERS)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`; ShieldActionPolicyTests. No screenshot (system UI).

## Phase completion criteria
F007 + F008 COMPLETE with evidence; device shield check recorded when a device is available.
**Phase status**: COMPLETE on simulator evidence (2026-12-01); device checks pending in BLOCKERS.
