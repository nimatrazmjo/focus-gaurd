# Sprint Contract — F002: onboarding + authorization

Feature: F002 — onboarding + `.individual` authorization, denied/revoked handling
Phase: 02 — Authorization + onboarding
Lane: single
Depends on: F001 (PR #1, not yet merged — branch stacked on feat/F001)
Date: 2026-12-01

## 0. Lane ownership
single lane — N/A. Touches `Shared/AppGroupStore.swift` (one Key case).

## 1. Scope & Acceptance Criteria
See `phases/PHASE-02-AUTHORIZATION.md`; each item maps to an `AuthorizationViewModelTests` test.

## 2. Edge cases
cancel, deny, restricted/unavailable/conflict/network/passcode errors, non-FamilyControls
error, revoke while running, revoke across relaunch, re-grant after revoke, double tap,
already approved, new iOS 26.4 status.

## 3. E2E
Device-only (Screen Time prompt can't run in simulator). Manual script in phase file.

## 4. Plan
AuthorizationClient seam (system + test fake) → AuthorizationViewModel → Onboarding /
AccessDenied / Home views → RootView routing + scenePhase refresh → tests.

## 5. Out of scope
Picker, web domains, blocking (Phase 03).

## 6. Budget & fit
~9 files, ~450 lines (half tests). New surface: App Group key `hadAuthorization`; test target
also compiles `FocusGuard/ViewModels`.

## 7. Risks
Seam with one prod user: justified by the test fake (simulator can't drive AuthorizationCenter).
