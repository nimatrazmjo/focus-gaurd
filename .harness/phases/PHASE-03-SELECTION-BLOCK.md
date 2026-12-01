# Phase 03 — Selection + Block now

## F003 — FamilyActivityPicker + persisted selection + counts
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F002

### Acceptance criteria
- [x] Home shows an "Apps to block" section with Choose/Change button presenting `familyActivityPicker(isPresented:selection:)`.
- [x] Selection persisted to App Group key `selection` on every real change (no rewrite when unchanged); survives relaunch.
- [x] Shows counts of selected apps and categories (+ websites picked in the picker, when > 0).
- [x] Empty selection shows guidance ("Choose Facebook and Instagram"); Clear Selection resets + persists empty.
- [x] Missing/corrupt stored selection → empty, no crash.
- [x] Logic in `SelectionViewModel`; views dumb; created in the composition root.
- [ ] Device: pick FB + IG → counts 2 apps; relaunch keeps them; extension can decode (verified in F005/F006). (BLOCKERS device checklist)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`; SelectionViewModelTests (non-empty via SelectionFixtures); screens `.harness/evidence/F003/01..03.png` (section rendered in a VStack; List wrapper on device).

## F004 — web domains (defaults + add/remove)
**Status**: IN PROGRESS
**Depends on**: F002

## F005 — Block now (apps + web)
**Status**: NOT STARTED
**Depends on**: F003, F004

## Phase completion criteria
F003–F005 COMPLETE with evidence; device checklist items recorded.
