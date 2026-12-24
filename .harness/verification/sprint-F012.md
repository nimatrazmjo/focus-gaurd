# Sprint Contract — F012: commitment lock

Feature: F012 · Phase: 07 · Lane: single · Depends on: F010 (merged) · Date: 2026-12-01

## 0. Lane ownership
single lane. Written BEFORE code. Edits Shared (new BlockLock, Names, AppGroupStore key,
ScheduledBlockHandler, BlockManager), the four view models, BlockNow/AppSelection/WebDomains/
Schedule/Status views, composition root, RootView, monitor extension; tests; README.

## 1. Scope & Acceptance Criteria
`phases/PHASE-07-COMMITMENT-LOCK.md` → F012. Map:
- duration + end date → BlockLockTests (1 / 365 days, out of range, minute rounding, end schedule).
- toggle-off refused while locked, allowed after end / legacy → BlockNowViewModelTests.
- auto-unblock → ScheduledBlockHandlerTests (expired lock clears + writes flag off; `.lockEnd` boundary reconciles) + BlockNowViewModelTests (lockEnd registered on ON, stopped on OFF, re-registered on refresh).
- edit lock → SelectionViewModelTests, WebDomainsViewModelTests, ScheduleViewModelTests.
- denyAppRemoval / automatic time → BlockManager (system store, device check).
- status text → BlockStatusTests.

## 2. Edge cases
Lock ends while app closed / open; app opened after the end; relaunch mid-lock; legacy manual
flag without end; schedule window + manual lock overlap (lock until = later of the two); empty
plan while locked; lockEnd registration failure (block kept, error shown, app-open fallback).
N/A: network.

## 3. E2E
Device: install on the user's iPhone, lock 1 day, check toggle disabled + shields + can't delete app.
Lock expiry over ≥1 day can't be waited for; covered by unit tests on the rule.

## 4. Plan
BlockLock (pure) → store key + handler expiry/lockedUntil → BlockManager escape hatches →
BlockNowViewModel lock + monitor → edit locks in Selection/WebDomains/Schedule VMs → views →
status → README → tests → verify → device install.

## 5. Out of scope
Blocking Settings › Screen Time access revocation (no API), per-app lock durations, extending a
running lock, unlock codes.

## 6. Budget & fit
~20 files, ~600 lines (≈50% tests). Lock check is used by 3 VMs → one closure from the
composition root (`lockedUntil`) over the shared handler (rule of three).
Actual (recorded 2026-12-24): PR #31 = 25 Swift files, +879/−84. Over budget; the PR includes the
review fixes #16–#22 (exact one-off lock end, locked picker merge, their tests), not in this plan.

## 7. Risks
`denyAppRemoval` blocks deleting ANY app while a block is applied (accepted: it's the only way to
stop deleting FocusGuard). DeviceActivity daily repeat for `.lockEnd` adds a second activity
(limit is ~20).
