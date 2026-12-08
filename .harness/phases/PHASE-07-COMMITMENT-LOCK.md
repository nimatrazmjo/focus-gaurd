# Phase 07 — Commitment lock (post-MVP, user request 2026-12-01)

## F012 — lock blocks so they can't be undone early
**Status**: IN REVIEW (merged to main via #31 and shipped in App Store 1.0 (3); Evaluator PASS + device checklist still to record)
**Depends on**: F010 (merged)

User: "once I blocked, I should not be able to unblock for specific amount of time … it should be
impossible to unblock it". Answers: pick a duration from 1 day up to 1 year; auto-unblock at the
end (even with the app closed); the daily schedule window is locked too while it runs.

### Acceptance criteria
- [ ] Turning Block now ON asks for a lock duration: 1–365 days (presets + day stepper), shows the end date/time, and starts only after confirming. Out-of-range durations are refused.
- [ ] While the Block now lock runs, Block now can't be turned off (toggle disabled, VM refuses); the UI shows "Locked until <date time>".
- [ ] At the lock end Block now turns itself off, even with the app closed: DeviceActivity monitors (`.lockEndExact`, one-off at the exact end pinned to its time zone; `.lockEnd`, daily repeat at the end's time of day as fallback) reconcile, and the shared rule treats an expired lock as OFF (writes the flag off). Opening the app after the end also shows it off.
- [ ] While locked (Block now lock or inside the saved schedule window): apps/categories/sites can't be removed (picker removals, Clear Selection), websites can't be removed (swipe delete, Restore Defaults that would drop one); adding is allowed. Inside the window the schedule can't be changed or disabled.
- [ ] Escape hatches closed while a Block now lock runs (not for plain schedule windows, #18): FocusGuard (any app) can't be deleted (`application.denyAppRemoval`), and the clock can't be changed by hand (`dateAndTime.requireAutomaticDateAndTime`).
- [ ] A Block now started before this feature (no end date) can still be turned off (no surprise lock).
- [ ] After re-approval / relaunch the lock-end monitor is re-registered while a lock runs.
- [ ] Status shows "Blocking now until <date time> (locked)".
- [ ] Known limit documented (README): turning off FocusGuard's Screen Time access in Settings still removes the blocks (iOS allows it; the lock resumes if access is re-granted before the end).
- [ ] Unit tests for every rule above; check-architecture clean; full verify green; installed and smoke-tested on the user's iPhone.

### Evidence expected
`./scripts/verify.sh`; BlockLockTests, ScheduledBlockHandlerTests, BlockNowViewModelTests,
SelectionViewModelTests, WebDomainsViewModelTests, ScheduleViewModelTests, BlockStatusTests;
device install via `xcrun devicectl`.

## Phase completion criteria
F012 COMPLETE with evidence.
