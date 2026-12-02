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
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F002

### Acceptance criteria
- [x] Defaults exactly: facebook.com, instagram.com, m.facebook.com, fb.com, l.instagram.com (used until the user edits).
- [x] Add: input normalized (trim, lowercase, strip scheme/path/query/port/userinfo/trailing dot); invalid, duplicate (after normalization) and over-limit (50) rejected with a message; draft kept on error, cleared on success.
- [x] Remove (swipe) and Restore Defaults; an edited list — even empty — persists and survives relaunch; corrupt stored list → defaults.
- [x] List lives in `Shared/WebDomainList` so BlockManager (F005) + monitor ext (F006) read the same data.
- [x] Logic in WebDomainList + WebDomainsViewModel; view dumb; wired in composition root.
- [ ] Device: add/remove via keyboard + swipe; TextField appearance (ImageRenderer draws TextField as a placeholder). (BLOCKERS)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`; WebDomainListTests + WebDomainsViewModelTests; `.harness/evidence/F004/01..04.png`
(section in a VStack; TextField shows as ImageRenderer placeholder — not evidence for the field).

## F005 — Block now (apps + web)
**Status**: COMPLETE (device checks deferred — BLOCKERS)
**Depends on**: F003, F004

### Acceptance criteria
- [x] `BlockPlan` maps selection apps → `shield.applications`, categories → `shield.applicationCategories` + `webDomainCategories` (`.specific`), picker web tokens → `shield.webDomains`, web list → `webContent.blockedByFilter = .specific(Set<WebDomain>)`; empty parts set to nil.
- [x] Named store `ManagedSettingsStore(named: .focus)`; clear = `clearAllSettings()` on that store only.
- [x] "Block now" toggle applies immediately and persists `manualBlockActive`; off clears.
- [x] Nothing selected and no websites → refuses with a message, stays off, store untouched.
- [x] Web-only and apps-only blocks allowed.
- [x] Editing selection/web list while blocking re-applies; an edit that empties targets turns blocking off; edits while off do nothing.
- [x] Launch never touches the system store (shields persist themselves).
- [ ] Device: FB/IG apps show the shield; facebook.com + instagram.com blocked in Safari (+ Chrome manual); off removes both. (BLOCKERS)
- [x] check-architecture clean; full verify green.

### Evidence expected
`./scripts/verify.sh`; BlockPlanTests + BlockNowViewModelTests; `.harness/evidence/F005/01..03.png`
(Toggle switch draws as an ImageRenderer placeholder; labels/footer/error show the state).

## Phase completion criteria
F003–F005 COMPLETE with evidence; device checklist items recorded. — MET 2026-12-01 (simulator evidence; device checklist pending in BLOCKERS).
