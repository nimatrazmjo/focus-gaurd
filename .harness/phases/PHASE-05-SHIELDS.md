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
**Status**: NOT STARTED
**Depends on**: F005

## Phase completion criteria
F007 + F008 COMPLETE with evidence; device shield check recorded when a device is available.
