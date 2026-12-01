# Phase 02 — Authorization + onboarding

## F002 — onboarding + `.individual` authorization
**Status**: IN REVIEW
**Depends on**: F001

### Acceptance criteria
- [x] Onboarding screen explains what the app does (apps, web, schedule, on-device) and asks for access.
- [x] Requests `AuthorizationCenter.requestAuthorization(for: .individual)`; double taps collapse to one request.
- [x] Approved → home screen; `approvedWithDataAccess` (iOS 26.4+) treated as approved.
- [x] Denied → access-denied screen with Try Again + Settings guidance.
- [x] User cancel → stays on onboarding, no error banner.
- [x] Every `FamilyControlsError` → user-facing message (cancel excepted); unknown errors too.
- [x] Revoked (approved earlier, flag persisted in App Group `hadAuthorization`) → distinct "turned off" copy, detected live (status publisher) and on foreground/relaunch (`refresh()` on scenePhase active).
- [x] Views dumb (values + closures); logic in `AuthorizationViewModel` (ObservableObject).
- [x] Edge cases covered by simulator tests (FakeAuthorizationClient).
- [ ] E2E: manual on device — fresh install → Allow → home; Settings revoke → "Access Turned Off". (needs DEVELOPMENT_TEAM)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`: build 0 warnings, AuthorizationViewModelTests pass.

## Phase completion criteria
F002 COMPLETE with evidence; device check recorded when a device is available.
