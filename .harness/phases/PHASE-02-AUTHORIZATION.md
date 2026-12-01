# Phase 02 — Authorization + onboarding

## F002 — onboarding + `.individual` authorization
**Status**: COMPLETE (device checks deferred — see BLOCKERS device checklist)
**Depends on**: F001

### Acceptance criteria
- [x] Onboarding screen explains what the app does (apps, web, schedule, on-device) and asks for access.
- [x] Requests `AuthorizationCenter.requestAuthorization(for: .individual)`; double taps collapse to one request.
- [x] Approved → home screen.
- [ ] `approvedWithDataAccess` (iOS 26.4+) treated as approved — code + test written; RUNTIME-PENDING (no iOS 26.4 sim runtime installed; test skips).
- [x] Denied → access-denied screen with Try Again + Settings guidance.
- [x] User cancel → stays on onboarding, no error banner.
- [x] Every `FamilyControlsError` (incl. iOS 26.4 `.unauthorized`) → user-facing message (cancel excepted); `@unknown default` so new SDK cases are flagged.
- [x] Revoked (approved earlier, flag persisted in App Group `hadAuthorization`) → distinct "turned off" copy, detected live (status publisher, hopped to main) and on foreground/relaunch (`refresh()` on scenePhase active).
- [x] Relaunch doesn't flash "turned off": `.checking` state while status is `.notDetermined` with prior approval, settles after a real publish or 1.5 s.
- [x] Stale error banner cleared on return from background only (a fresh error survives the system sheet closing).
- [x] Views dumb (values + closures); logic in `AuthorizationViewModel` (ObservableObject).
- [x] Edge cases covered by simulator tests (FakeAuthorizationClient).
- [ ] E2E: manual on device — fresh install → Allow → home; Settings revoke → "Access Turned Off"; relaunch while approved shows no "turned off" flash (1.5 s settle heuristic). (needs DEVELOPMENT_TEAM)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`: build 0 warnings, AuthorizationViewModelTests pass. Screens: `.harness/evidence/F002/*.png` (`./scripts/render-evidence.sh F002`).

## Phase completion criteria
F002 COMPLETE with evidence; device check recorded when a device is available.
