# CHANGELOG — completed implementation, with evidence

Newest first. One entry per feature that reached `COMPLETE`. An entry is not valid without
reproducible evidence (see `verification/acceptance-evidence.md`).

## Template
```
## <YYYY-MM-DD> — <FID> <feature name> — COMPLETE
Branch/commit: <branch> @ <sha>   PR: <url>   CI: <green + link>
Evidence:
  - <exact command> -> <result / test id / artifact path>
  - full suite: <command> -> <N passed, 0 failed> (no regressions)
  - e2e: <command> -> <scenarios passed / N-A not user-facing> (trace: .harness/evidence/<FID>/)
  - edge cases: <the applicable edge-cases.md categories covered, by test>
Evaluator: acceptance=_ correctness=_ boundaries=_ modularity=_ evidence=_ simplicity=_ => avg _._  (PASS)
Notes: <anything the next agent should know>
```

<!-- entries go below, newest first -->

## 2026-12-24 — F018 release 1.1 (6) — IN REVIEW (submitted)
Branch: chore/build-6 (off main @ fe1fc14, PR #50 merged). Why: 1.1 (5) has the screen time scroll bug.
Evidence:
  - integrated main @ fe1fc14 -> ./scripts/verify.sh: 239 tests, 12 skipped, 0 failures; check-architecture clean
  - build 6: verify.sh same result; xcodebuild archive (Release) + exportArchive app-store-connect ok
  - ./scripts/check-release.sh build/release-6/export/FocusGuard.ipa -> "release: ok (5 bundles, version 1.1 6)"
  - What's New + review note updated for reports on Home (docs/APP_STORE_METADATA.md)
  - PR #51 merged; main @ 1f6a3c8 -> ./scripts/verify.sh: 239 tests, 12 skipped, 0 failures; check-architecture clean
  - upload -> "Upload succeeded"; App Store Connect: 1.1 (5) removed from review, build 6 attached, new What's New +
    review notes, export compliance "none of the algorithms" (user confirmed); submitted 22:06 -> "Waiting for Review"

## 2026-12-24 — F014–F017 Screen time scrolling + UX — scrolling confirmed on device
Branch: feat/F014-scroll. User report: Screen time wouldn't scroll. Cause: the remote report view takes
every touch in its area, so a host ScrollView can't scroll over it (allowsHitTesting(false) on the
report did not help on device; Apple forums 835517, unanswered).
Changed (user request): no separate Screen time page; week, today and apps reports sit at the end of
Home under a host layer that takes the touches (a tab version came first). Separate
UX review applied: slow-load hint sits behind the report, Today leads with the total, clearer Apps
changes, uncapped text size (charts still capped), only arrows colored, last week always left.
Evidence:
  - device: user reports Home scrolls smoothly on their iPhone 17 Pro Max (2026-12-24, inline build with the same
    touch layer; 8f248b8 installed right after). Rest of the PHASE 08 DEVICE CHECKLIST still open
  - signed device build ok; full suite with renders -> 239 tests, 2 skipped, 0 failures; check-architecture clean
  - PR #50 review (separate agent): 3 must-fix, all fixed: top apps cut off at accessibility sizes (new
    UsageReportPageTests check every report fits its row), arrow contradicting the total, VoiceOver reading
    covered loading text. Its probe: a 2% host layer over another remote view let a List scroll in the simulator
  - re-review of 8f248b8: 1 must-fix (top apps still cut off with realistic data: test data was too mild). Fixed:
    comparison on its own line, taller accessibility row, heavy-week fixture + xLarge/xxLarge in the fit test.
    Re-run: signed device build ok; 239 tests, 2 skipped (renders on), 0 failures; check-architecture clean
  - re-review of 5c47888: CLEAN (250 data/width/text-size combinations fit; test fails on the old layout)
  - renders: .harness/evidence/F014–F017 (F016/05-screen-both-cards removed: that layout is gone, as are the F014 renders)
NOT in 1.1 (5), which is in App Review with the scroll bug.

## 2026-12-24 — F012 Evaluator round 1 REVISE + fixes — still IN REVIEW
Branch: feat/F012-closeout. Evaluator on main @ c721249: acceptance=1 correctness=3 boundaries=5
modularity=5 evidence=2 simplicity=4 => avg 3.3 REVISE (no device proof is the hard blocker).
Fixed (NOT in 1.1 (5), ships in the next build): stale "automatic end couldn't be scheduled" warning
cleared on refresh; start() during a running lock refused (no UI path existed); stale "Can't remove
websites" error cleared after a successful removal. F012 renders regenerated with current copy;
over-budget reason recorded in sprint-F012; F012 device checklist added to BLOCKERS (was missing).
Not changed: unreadable lock end still counts as unlocked (fail open beats a lock with no end);
BlockManager escape hatches stay device-checked per sprint-F012 §1.
Evidence:
  - device build (unsigned) -> exit 0; full simulator suite -> 237 tests, 13 skipped, 0 failures
  - PR #49 reviewed by a separate agent: CLEAN, 6 nits, 5 fixed (incl. editing targets mid-lock hid the automatic-end warning)
  - check-entitlements ok; check-architecture clean

## 2026-12-24 — F018 release 1.1 (5) — IN REVIEW (submitted)
Evidence:
  - xcodebuild archive (Release, automatic signing) -> ARCHIVE SUCCEEDED; exportArchive app-store-connect -> EXPORT SUCCEEDED
  - ./scripts/check-release.sh build/release/export/FocusGuard.ipa -> "release: ok (5 bundles, version 1.1 5)"
  - all 5 embedded profiles: iOS Team Store, get-task-allow false, no devices, family-controls true
  - upload -> "Upload succeeded"; App Store Connect: version 1.1 created, build 5 attached, export compliance "none of the algorithms", description (adds SEE YOUR SCREEN TIME; fixes 1.0's mid-word line breaks), What's New + review notes from docs/APP_STORE_METADATA.md; Submitted -> "1.1 Waiting for Review"
  - 1.0 (4) observed "Ready for Distribution"

## 2026-12-24 — F018: .usagereport App ID + distribution entitlement
Evidence:
  - Apple Developer › Identifiers: com.nimat.focusguard.usagereport (explicit) registered with Family Controls (Development + Distribution), no App Group; Capability Requests shows Family Controls (Distribution) "Assigned" (team already held it).
F018 still BLOCKED on user: Archive → Export → check-release.sh → upload 1.1 (5).

## 2026-12-24 — Phase 08 integration: F014–F018 prep landed on main
Stacked PRs #40–#45 merged into their base branches (only #39 reached main), so feat/F018 (holds
the whole stack) merged origin/main (tree-identical to F013) and went to main in one PR.
Evidence:
  - integrated feat/F018 @ merge of origin/main -> ./scripts/verify.sh: entitlements ok; 232 tests, 13 skipped, 0 failures; check-architecture clean

## 2026-12-24 — F018 release 1.1 — BLOCKED (prep done)
Branch: feat/F018. Version 1.1 / build 5; new scripts/check-release.sh (app + PlugIns + Extensions:
signed entitlements, privacy manifest, one version); docs (RELEASE 5 bundle IDs + gate, PRIVACY
usage-chart paragraph, metadata 1.1 copy + review note).
Evidence:
  - ./scripts/verify.sh -> entitlements ok; 232 tests, 13 skipped, 0 failures; check-architecture clean
  - check-release.sh on ad-hoc signed device build -> "release: ok (5 bundles, version 1.1 5)";
    report ext signed with App Group -> fails; unsigned build -> fails (5 bundles listed)
  - PrivacyInfo.xcprivacy present in all 5 bundles (no tracking, no collected data)
Blocked on: user Family Controls (Distribution) request for com.nimat.focusguard.usagereport.

## 2026-12-24 — F017 top apps this week vs last week — COMPLETE
Branch/commit: feat/F017 @ b07a8d4   PR: (see PROJECT_STATE; base feat/F016)
Evidence:
  - ./scripts/verify.sh -> BUILD SUCCEEDED; Executed 232 tests, 13 skipped, 0 failures; check-architecture clean
  - tests: TopUsageTests (7: ranking incl today vs finished-days delta, Monday morning no delta, used-later-last-week not new, limit + stable ties, unused/future/out-of-window excluded, zero last week, dayIndex/todayIndex); UsageComparisonTests still green after day-index extraction
  - renders: .harness/evidence/F017/01-top-five, 02-new-this-week, 03-empty
  - e2e: report blank in simulator; app labels (Label(token)) device-only -> PHASE 08 DEVICE CHECKLIST (BLOCKERS, F017 steps)
Evaluator: r1 REVISE (today-partial vs full-day delta; "new" for apps used later last week; double VoiceOver) -> fixed. r2: acceptance=5 correctness=4 boundaries=5 modularity=5 evidence=4 simplicity=4 => avg 4.5 (PASS); r2 follow-ups fixed in b07a8d4.

## 2026-12-22 — F016 today by hour — COMPLETE
Branch/commit: feat/F016 @ 8ea0765   PR: (see PROJECT_STATE; base feat/F015)
Evidence:
  - ./scripts/verify.sh -> BUILD SUCCEEDED; Executed 224 tests, 12 skipped, 0 failures; check-architecture clean
  - tests: UsageHoursTests (6: todayFilter shape + day-stable, buckets/nil≠0/sum, other days + future ignored, empty + peak tie, fall-back repeated hour summed, spring-forward empty hour); UsageReportContextIDTests (todayHourly)
  - renders: .harness/evidence/F016/01-today, 02-late-evening, 03-early-morning, 04-empty, 05-screen-both-cards
  - e2e: report blank in simulator -> PHASE 08 DEVICE CHECKLIST (BLOCKERS, F016 steps)
Evaluator: r1 REVISE (midnight label cut, "lighter" wrong in dark mode, no 23 h test, budget, checklist) -> fixed. r2: acceptance=5 correctness=4 boundaries=5 modularity=5 evidence=5 simplicity=4 => avg 4.7 (PASS); r2 should-fix (labels offset one hour) fixed in 8ea0765 with slot-spanning RectangleMark.

## 2026-12-21 — F015 week comparison chart — COMPLETE
Branch/commit: feat/F015 @ 42f4744   PR: (see PROJECT_STATE; base feat/F014)
Evidence:
  - ./scripts/verify.sh -> BUILD SUCCEEDED; Executed 217 tests, 11 skipped, 0 failures; check-architecture clean
  - tests: UsageComparisonTests.testCompletedAverageWithoutLastWeek, testPartialLastWeekKeepsThisWeekAverage; UsageFormatTests.testFlatAndSpokenDelta
  - renders: .harness/evidence/F015/01-full-week … 08-partial-last-week (full, partial, first day, no last week, heavy >12 h, minutes, empty, partial last week)
  - e2e: report blank in simulator -> PHASE 08 DEVICE CHECKLIST (BLOCKERS; incl. VoiceOver/Dynamic Type/dark mode)
  - edge cases: empty, first day, partial/missing weeks, heavy, tiny values, ~0% delta, non-finite
Evaluator: r1 REVISE (headline number depended on last week; avg label covered by bars; 0% colour; a11y evidence) -> fixed. r2: acceptance=4 correctness=4 boundaries=5 modularity=5 evidence=4 simplicity=4 => avg 4.3 (PASS); r2 nits fixed in 42f4744.

## 2026-12-20 — F014 report extension target + usage screen — COMPLETE
Branch/commit: feat/F014 @ 2546821   PR: (see PROJECT_STATE; base chore/harness-phase-08)
Evidence:
  - ./scripts/verify.sh -> BUILD SUCCEEDED; Executed 213 tests, 10 skipped, 0 failures; check-architecture clean
  - built app: FocusGuard.app/Extensions/UsageReportExtension.appex, CFBundleIdentifier com.nimat.focusguard.usagereport, EXExtensionPointIdentifier com.apple.deviceactivityui.report-extension; entitlements family-controls only (check-entitlements asserts no App Group)
  - planted violations (rule 2 UIKit, rule 4 ManagedSettings in Reports, rule 7 UserDefaults) -> check-architecture exit 1; removed -> clean (also re-run by Evaluator incl. App Group plant)
  - renders: .harness/evidence/F014/01-home-row.png, 02-report-summary.png, 03-report-empty.png, 04-usage-screen.png
  - e2e: report is blank in the simulator -> PHASE 08 DEVICE CHECKLIST (BLOCKERS)
  - edge cases: blank/slow report (spinner + 10 s hint), stale report (refresh after background + day change), no data (empty state), revoke (RootView)
Evaluator: acceptance=4 correctness=3 boundaries=5 modularity=5 evidence=4 simplicity=4 => avg 4.2 (PASS); non-blocking findings fixed in 2546821 (error hint, inactive→active refresh, screen render)
Notes: distribution entitlement for .usagereport is a user action (BLOCKERS) before F018.

## 2026-12-20 — F013 pure usage core — COMPLETE
Branch/commit: feat/F013 @ 9932c83   PR: (see PROJECT_STATE)
Evidence:
  - ./scripts/verify.sh -> BUILD SUCCEEDED; Executed 212 tests, 9 skipped, 0 failures; check-architecture clean (re-run by Evaluator, clean tree)
  - tests: UsageWindowTests (6), UsageComparisonTests (13: pairs, like-for-like paired average, missing≠0, first day, out-of-window/future, summing, TZ shift ±11 h both ways, DST spring/fall, Sunday-first), UsageFormatTests (2), UsageReportContextIDTests (1)
  - e2e: N/A — not user-facing (sprint-F013 §3)
  - edge cases: empty, partial week, DST 23/25 h, time zone, midnight, year boundary, locale week start, non-finite input
Evaluator: r1 REVISE (todayFilter missing, unpaired averages flipped delta, ±12 h edge, ∞ crash, test gaps) -> fixed. r2: acceptance=5 correctness=5 boundaries=5 modularity=5 evidence=4 simplicity=4 => avg 4.7 (PASS)
Notes: F015 must handle "no pair" (last week empty) — thisWeekAverage is nil then; show this-week-only average.

## 2026-12-09 — Release 1.0 (build 4) uploaded after entitlement rejection
Branch/commit: main @ 6517a8a   PRs: #37 build 3 → 4 (merged); #36 closed (stale base, superseded)
Evidence:
  - App Review rejected 1.0 (3): "app uses Screen Time APIs but not submitted with the Family Controls entitlement".
  - Apple assigned Family Controls (Distribution) entitlement to account 2026-12-09.
  - Pre-commit ./scripts/verify.sh on #37 → green (device build, full sim suite, check-architecture clean).
  - `xcodebuild archive` (Release, generic iOS, -allowProvisioningUpdates) → ARCHIVE SUCCEEDED, CFBundleVersion 4.
  - `xcodebuild -exportArchive` (app-store-connect, export) → IPA; `codesign -d --entitlements` on app + 3 appex: family-controls true, get-task-allow false, profiles "iOS Team Store Provisioning Profile: com.nimat.focusguard[.monitor|.shieldaction|.shieldconfig]".
  - `xcodebuild -exportArchive` (destination upload) → "Upload succeeded".
Changes: project.yml CURRENT_PROJECT_VERSION 3 → 4.
Notes: 2026-12-07 entry claimed distribution profiles included family-controls for build 3 — App Review disagreed; distribution entitlement was not yet granted then. Correction recorded here. Pending: user attaches build 4 + resubmits. Next upload needs build ≥ 5.

## 2026-12-07 — Release 1.0 (build 3) submitted to App Review
Branch/commit: main @ a860638   PRs: #32 release guide, #33 release prep, #34 iPhone-only (each reviewed by a separate agent, merged)
Evidence:
  - ./scripts/verify.sh on #33 and #34 → 190 tests, 9 skipped, 0 failures; check-architecture clean.
  - Release archive (`xcodebuild archive`, Release, generic iOS) → app + 3 extensions all 1.0 (3), UIDeviceFamily [1], PrivacyInfo.xcprivacy in each bundle.
  - `xcodebuild -exportArchive` (app-store-connect, upload) → "Upload succeeded" for builds 1, 2, 3; App Store distribution profiles for all 4 bundle ids include family-controls.
  - Dev build installed on a physical iPhone via devicectl; user screenshots show Block now locked + status (device run of F012 lock).
  - User submitted 1.0 (3) for App Review in App Store Connect 2026-12-07.
Changes: Shared/PrivacyInfo.xcprivacy (UserDefaults 1C8F.1/CA92.1); Info.plists read $(MARKETING_VERSION)/$(CURRENT_PROJECT_VERSION) (were hardcoded 1.0/1); TARGETED_DEVICE_FAMILY "1" per target (XcodeGen presets forced "1,2" → ASC demanded iPad screenshots); docs/APP_STORE_METADATA.md + docs/PRIVACY.md.
Notes: build 1 = 1.0 (1) without manifest, build 2 = iPad-capable; only build 3 is attached to 1.0. Next upload must be build ≥ 4. F012 still lacks a recorded Evaluator PASS (see ROADMAP).

## 2026-12-02 — F012 review fixes (issues #16–#22) — merged into feat/F012
Branch/commit: feat/F012 @ 9108b3c   PRs: #23–#29 (each reviewed by a separate agent, merged into feat/F012)
Evidence: ./scripts/verify.sh on each PR → final 190 tests, 9 skipped, 0 failures; 0 build warnings; check-architecture clean.
- #16/#23 toggle no longer shows ON after the monitor ends the lock (isActive re-reads flag).
- #17/#24 one-off `.lockEndExact` pinned to date+time zone; daily `.lockEnd` fallback. Device acceptance of the one-off schedule UNVERIFIED.
- #18/#25 denyAppRemoval/requireAutomaticDateAndTime only while a Block now lock runs (DECISIONS + phase 07 criterion updated).
- #19/#26 lock copy: no absolute promises; names Settings › Screen Time exit; "Blocked in Safari".
- #20/#27 lock-end preview re-renders each minute (matches stored end).
- #21/#28 locked picker session merges (old ∪ new): additions kept, removals undone.
- #22/#29 lock query handler built once.
Notes: F012 still IN PROGRESS — needs user device check (incl. #17 one-off schedule, #18 delete allowed during schedule window) then PR feat/F012 → main.

## 2026-12-01 — F012 commitment lock — IN PROGRESS (not complete)
Branch/commit: feat/F012 @ 5497fd5
Progress so far: ./scripts/verify.sh -> 179 tests, 9 skipped, 0 failures; check-architecture clean; signed build installed on the user's iPhone via devicectl. Evaluator pass running; device check by user pending. Note: check-architecture now skips `.claude/` (agent worktrees).

## 2026-12-01 — integration: F001–F011 merged to main
Branch/commit: main @ 7a32793   PRs: #1–#12
Evidence:
  - stacked merges (#4–#9) had landed in intermediate branches, not main; retargeted #11, #12 to main and merged → `git rev-list origin/main..origin/feat/F011` = 0
  - full suite on integrated main: ./scripts/verify.sh -> 151 tests, 8 skipped, 0 failures; device build ok; check-architecture clean

## 2026-11-30 — F001 project foundation — COMPLETE
- Built: XcodeGen project.yml (app + 3 extensions embedded + host-less FocusGuardTests),
  entitlements declared in project.yml (family-controls + App Group) and generated to 4 files,
  Shared skeleton (AppGroupStore, BlockManager, Schedule, Names, Log), extension principal-class
  stubs, scripts/verify.sh, scripts/check-architecture.sh, scripts/check-entitlements.sh.
- Round 1 (Evaluator REVISE 3.0): entitlements were emptied by xcodegen (no `properties:`);
  check-architecture could exit 0 on violations (SIGPIPE under pipefail) and missed
  attributed/scoped imports, block-style sources, `static var shared`. Correction: the earlier
  claim "4 entitlements files (family-controls + App Group)" was false at that commit.
- Round 2 evidence: `./scripts/verify.sh` → `entitlements: ok (group.com.nimat.focusguard)`,
  `** BUILD SUCCEEDED **` (0 warnings), `Executed 9 tests, with 0 failures` (iPhone 17 Pro sim,
  iOS 26.2), `check-architecture: clean`. Probe copy with 11 planted violations (attributed +
  scoped imports, 6 view files, block-style sources incl. FocusGuard, `static  var shared`,
  group literal in extension) → all 11 reported, exit 1.
- Evaluator round 2 (separate agent): PASS — acceptance=5, correctness=4, boundaries=5,
  modularity=5, evidence=4, simplicity=4 => avg 4.5. Follow-ups fixed: multi-import lines
  (`;`), rules 5/6 now scan every .swift outside build/.git, loop-state refreshed. Remaining:
  unused skeleton members get callers in F002–F006; device provisioning manual (BLOCKERS).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/1

Evidence: `./scripts/verify.sh` exit 0 — entitlements ok, BUILD SUCCEEDED (0 warnings), 9/9
simulator tests (iPhone 17 Pro, iOS 26.2), check-architecture clean; Evaluator PASS 4.5.

## 2026-12-01 — F002 onboarding + authorization — COMPLETE
- Built: AuthorizationClient seam, AuthorizationViewModel (approved/denied/notDetermined,
  revoked via App Group flag, error mapping, double-tap guard, scenePhase refresh),
  OnboardingView, AccessDeniedView, HomeView placeholder, StatusBanner; 12 VM tests.
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 21 tests 0 failures
  (1 skipped: approvedWithDataAccess needs iOS 26.4 sim runtime), check-architecture clean.
- Evaluator round 1: REVISE 3.5 — refresh() untested (mutation survived), publisher not hopped
  to main, relaunch could flash "turned off", `.unauthorized` (iOS 26.4) unmapped, evidence gaps.
- Round 2: `.receive(on: main)`; `.checking` settle state; refresh clears stale error;
  exhaustive switches with `@unknown default` (+ `.approvedWithDataAccess`, `.unauthorized`);
  composition root in FocusGuardApp; fake `silentStatus` → refresh-only tests; screenshots
  `.harness/evidence/F002/01..06.png`. Mutation: emptied refresh() → 5 failures.
  `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 27 tests 0 failures (2 skipped: 26.4
  runtime-pending + opt-in evidence render), check-architecture clean. [corrected in round 3]
- Evaluator round 2: REVISE 4.0 — refresh() cleared errors on every activation (swallowed a
  fresh error when the system sheet closed); `.checking` guard + `.receive(on: main)` untested.
- Round 3: error cleared only on background→active (`refresh(returningFromBackground:)`,
  RootView tracks `.background`); tests for activation-keeps-error, checking guard vs initial
  emission + launch refresh, off-main publish delivered on main. Mutants (no guard / no hop)
  → 2 / 1 failures. `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings),
  30 tests 0 failures (2 skipped), check-architecture clean.
- Evaluator round 3 (separate agent): PASS — acceptance=4, correctness=3 (capped: no device
  E2E), boundaries=5, modularity=4, evidence=4, simplicity=4 => avg 4.0. Mutants all killed;
  AuthorizationViewModelTests x25 iterations: 475 passes, 0 failures. Follow-up fixed:
  00-checking.png was an ImageRenderer "unsupported view" placeholder → removed, not evidence.
- Deferred (DECISIONS 2026-12-01): device E2E + approvedWithDataAccess runtime check → device
  checklist (BLOCKERS), run once DEVELOPMENT_TEAM is set.
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/2

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 30 tests 0 failures (2
skipped), check-architecture clean; screens `.harness/evidence/F002/01..05.png` (06-home removed in F003: the old HomeView it
showed was replaced by a list); Evaluator PASS 4.0.

## 2026-12-01 — F003 picker + persisted selection — COMPLETE
- Built: SelectionViewModel (persist on change, skip unchanged, corrupt → empty, clear, counts),
  HomeView with AppSelectionSection + `familyActivityPicker`, wired in FocusGuardApp; 8 tests
  (11 after round 2).
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 38 tests 0 failures (2 skipped)
  [corrected from 39], check-architecture clean.
- Evaluator round 1: REVISE 3.5 — counts unproven (swap mutants survived); false claim that
  tokens can't be minted; section was renderable; wrong test count; stale F002 evidence line.
- Round 2: SelectionFixtures (crafted tokens) → counts 2/1/3, non-empty persist+relaunch, clear
  after non-empty; swap mutant → 2 failures; static counts(for:) inlined; section renders
  `.harness/evidence/F003/01..03.png`. `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings),
  42 tests 0 failures (3 skipped: 26.4 runtime + 2 opt-in renders), check-architecture clean.
- Evaluator round 2 (separate agent): PASS — acceptance=4, correctness=3 (capped: no device
  E2E), boundaries=5, modularity=5, evidence=4, simplicity=4 => avg 4.2. All mutants killed.
  Follow-up fixed: render tests write only to their own `.harness/evidence/<FID>/` (script no
  longer mixes F002/F003); regenerate with `./scripts/render-evidence.sh`.
- Deferred: real picker + List wrapper on device (BLOCKERS device checklist).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/3

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 42 tests 0 failures (3
skipped), check-architecture clean; screens `.harness/evidence/F003/01..03.png`
(`./scripts/render-evidence.sh`); Evaluator PASS 4.2.

## 2026-12-01 — F004 web domains — COMPLETE
- Built: Shared/WebDomainList (defaults, normalize, validate, 50 cap, load/save), WebDomainsViewModel
  (add/remove/reset, errors), WebDomainsSection on home, composition-root wiring; 18 tests.
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 60 tests 0 failures (4 skipped:
  26.4 runtime + 3 opt-in renders), check-architecture clean. Screens `.harness/evidence/F004/01..04.png`
  (`./scripts/render-evidence.sh`); the TextField renders as an ImageRenderer placeholder — field on device.
- Evaluator round 1 (separate agent): PASS — acceptance=4, correctness=3 (capped: no device
  E2E), boundaries=5, modularity=5, evidence=4, simplicity=5 => avg 4.3. 23 mutants, 19 killed.
- Follow-ups fixed: tests for the 4 survivors (trailing "..", 254-char host with valid labels,
  underscore, distinct/literal messages) → all 4 now killed; canAdd trims newlines and Return on an
  empty field is a no-op; load re-applies normalize/dedupe/≤50 to the stored list; tracking synced.
- Deferred: keyboard/swipe/TextField on device (BLOCKERS).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/4

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 64 tests 0 failures (4
skipped), check-architecture clean; screens `.harness/evidence/F004/01..04.png`
(`./scripts/render-evidence.sh`); Evaluator PASS 4.3.

## 2026-12-01 — F005 Block now — COMPLETE
- Built: Shared BlockPlan + Blocking + BlockManager (shield apps/categories/web tokens, web
  filter `.specific`, named `.focus` store), BlockNowViewModel (apply/clear, persist, refuse
  empty, retarget on edits), BlockNowSection at top of Home; 14 tests.
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 78 tests 0 failures (5 skipped:
  26.4 runtime + 4 opt-in renders), check-architecture clean. Screens `.harness/evidence/F005/01..03.png`
  (`./scripts/render-evidence.sh`); Toggle switch = ImageRenderer placeholder.
- Evaluator round 1 (separate agent): PASS — acceptance=4, correctness=4, boundaries=5,
  modularity=4, evidence=4, simplicity=4 => avg 4.2. 18/18 valid mutants killed; BlockManager
  writes checked against the iPhoneOS 27.2 ManagedSettings swiftinterface.
- Follow-ups fixed: BlockPlan fields `let` (no dead defaults); editing targets clears the
  refusal message (+1 test); device risks added to BLOCKERS (token cap, filter vs shield,
  Private Browsing, edit-while-on); tracking synced.
- Deferred: actual shielding on device (BLOCKERS) — the core "done when".
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/5

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 79 tests 0 failures (5
skipped), check-architecture clean; screens `.harness/evidence/F005/01..03.png`; Evaluator PASS 4.2.

## 2026-12-01 — F006 daily schedule + monitor extension — COMPLETE
- Built: Shared Schedule (minutes, overnight, validation, DeviceActivitySchedule, contains),
  Shared ScheduledBlockHandler (start → BlockPlan apply; end → clear unless manual block),
  monitor extension adapter, ActivityScheduling seam, ScheduleViewModel (save/stop/start,
  apply-or-clear for "now", failure restore, summary), ScheduleSection on Home; 26 tests.
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 106 tests 0 failures (6 skipped:
  26.4 runtime + 5 opt-in renders) [corrected from 105/5], check-architecture clean. Screens `.harness/evidence/F006/01..03.png`
  (`./scripts/render-evidence.sh`); Toggle/DatePickers are ImageRenderer placeholders.
- Evaluator round 1: REVISE 4.2 — time zone snapshotted at launch (TZ change → wrong window
  saved; DST shifted 02:30→03:00); 4 surviving mutants (disable-inside clears, re-save inside
  keeps shields, no restore of a disabled schedule, disable with invalid draft); wrong counts.
- Round 2: draft kept as wall-clock minutes, DatePicker Dates computed on demand with an
  autoupdating calendar; +7 tests (TZ change after launch, DST at launch, the 4 mutants, literal
  messages). `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 113 tests 0 failures (6
  skipped), check-architecture clean.
- Evaluator round 2 (separate agent): PASS — acceptance=4, correctness=4, boundaries=5,
  modularity=5, evidence=5, simplicity=5 => avg 4.7. TZ (NY→Tokyo) + DST probes pass; round-1
  survivors V4/V5/V7/V10/V12 and 3 new mutants killed.
- Known (display only): on spring-forward day a saved 02:30 shows as 03:00 in the picker; stored
  value unchanged. Deferred to F010: Block now OFF inside a window; selection edits mid-window.
- Deferred: schedule fires with the app closed — device (BLOCKERS).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/6

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 113 tests 0 failures (6
skipped), check-architecture clean; screens `.harness/evidence/F006/01..03.png`; Evaluator PASS 4.7.

## 2026-12-01 — F007 custom shield configuration — COMPLETE
- Built: Shared ShieldContent (title naming app/site with fallbacks, trim, 40-char truncation,
  subtitle, Close, icon), ShieldConfigurationExtension overriding all 4 data-source methods; 6 tests.
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 119 tests 0 failures (6 skipped),
  check-architecture clean. No screenshot: system-rendered shield → device checklist.
- Evaluator round 1 (separate agent): PASS — acceptance=4, correctness=4, boundaries=5,
  modularity=5, evidence=4, simplicity=5 => avg 4.5. 20 mutants, 18 killed.
- Follow-ups fixed: no space before "…"; domains truncate from the front (site name kept);
  tests for 41 chars, literal subtitle, space/dot edges (the 2 survivors now covered); unused
  Equatable removed; device step clarified (picker websites get this shield, typed-list
  domains get Safari's Restricted page); handoff synced.
- Deferred: shield appearance on device (BLOCKERS).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/7

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 122 tests 0 failures (6
skipped), check-architecture clean; Evaluator PASS 4.5.

## 2026-12-01 — F008 shield action (Close) — COMPLETE
- Built: Shared ShieldActionPolicy (primary → .close; secondary + iOS 26.4 submenu → .none;
  never .defer), ShieldActionExtension (3 overrides, completionHandler once, logs via Log.shield); 3 tests.
- Evaluator round 1 (separate agent): PASS — acceptance=4, correctness=4, boundaries=5,
  modularity=5, evidence=4, simplicity=5 => avg 4.5. Mutants 7, killed 4 (3 survivors untestable
  on ≤26.2: submenu + @unknown default). Suite also green on iOS 17.2 sim; 26.4 symbols weak-linked.
- Follow-ups fixed: submenu acceptance split + deferred to device checklist; Console `shield`
  check added to BLOCKERS; sprint §1 test map, §2 N/A, §6 neighbors; magic-range test removed.
- Process: F008 coded before F007 review closed (sprint §0) — ruled harmless, not to repeat.
- Phase 05 COMPLETE (simulator evidence; device checks in BLOCKERS).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/8

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 125 tests 0 failures (7
skipped: 2 × iOS 26.4-only, 5 opt-in renders), check-architecture clean; Evaluator PASS 4.5.

## 2026-12-01 — F009 status screen — COMPLETE
- Built: pure BlockStatus (off / Block now / scheduled until end / window on but nothing
  selected; next window Today/Tomorrow from the SAVED schedule), dumb StatusSection first on Home
  inside TimelineView(.everyMinute); ScheduleViewModel.timeText made nonisolated (pure); 12 tests.
- Contract + phase file written before code (3a7e291).
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 138 tests 0 failures (8 skipped:
  2 iOS 26.4-only + 6 opt-in renders), check-architecture clean.
- Evidence: `.harness/evidence/F009/01..05.png` (idle, before window, scheduled, Block now, nothing selected).
- Evaluator round 1 (separate agent): REVISE — acceptance=3, correctness=2, boundaries=5,
  modularity=5, evidence=3, simplicity=4 => avg 3.7. TimelineView around one Section broke the
  List layout (header inside card, gap, crowded rows) on iOS 26.2 + 17.2; VStack renders hid it.
  BlockStatus logic: 11/11 mutants killed.
- Fixed: TimelineView now wraps the whole List; "Allowed" row is a plain HStack (Label inside
  LabeledContent left an oversized row); hasTargets uses BlockPlan.isEmpty (same test as monitor).
- Real-layout evidence: `.harness/evidence/F009/06-home-sim-ios26.2.png`, `07-home-sim-ios17.2.png`
  — app run in the simulator from a scratch copy with an uncommitted patch (RootView forced to
  `.approved`, a saved window seeded around "now"), `xcrun simctl io screenshot`.
- Evaluator round 2 (separate agent): PASS — acceptance=5, correctness=4, boundaries=5,
  modularity=5, evidence=4, simplicity=5 => avg 4.7. Re-checked layout on iOS 26.2 + 17.2 sims
  and saw status flip at window start (minute refresh works).
- Deferred: status derived from saved state, not live shields (empty-at-start window, Block now
  OFF inside window) → F010; device checks (text field / date picker survive minute tick) → BLOCKERS.
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/9

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 138 tests 0 failures (8
skipped), check-architecture clean; `.harness/evidence/F009/01..07.png`; Evaluator PASS 4.7.

## 2026-12-01 — F010 edge cases — COMPLETE
- Built: one shield rule `ScheduledBlockHandler.reconcile` (Block now ON or saved window active,
  AND non-empty plan → apply; else clear; skipped with a fault log when Screen Time isn't
  approved). Used by monitor start/end, Block now, target edits, schedule save, and new
  `ScheduleViewModel.resume()` (re-register + reconcile on every approval / approved launch).
  `BlockNowViewModel.accessLost()` on revoke (Block now OFF, store cleared, schedule kept).
  RootView drives both via `.task(id: auth.state)`.
- Fixes F009/F006 follow-ups: Block now OFF inside a window keeps schedule shields; picks made
  mid-window apply immediately; status (F009) now matches the shields the app applies.
- Contract + acceptance written before code (6fc6c81). DECISIONS: 3 entries.
- Verify: `./scripts/verify.sh` → BUILD SUCCEEDED (0 warnings), 153 tests 0 failures (8 skipped),
  check-architecture clean. No UI change → no screenshots.
- Evaluator round 1 (separate agent): REVISE — acceptance=3, correctness=3, boundaries=5,
  modularity=4, evidence=4, simplicity=4 => avg 3.8. Mutants 14, killed 13. Defects: (1) auth
  gate could silently skip a scheduled block on a stale extension read; (2) a launch-time stale
  `.notDetermined` → accessLost wiped Block now; (3) resume skipped reconcile with schedule off.
- Fixed: gate removed (extension logs auth status instead); accessLost removed — revoke changes
  no state, re-approval `resume()` re-applies; resume always reconciles and clears a stale error;
  test for the targetsChanged survivor; acceptance + DECISIONS revised.
- Verify: 151 tests 0 failures (8 skipped), 0 warnings, check-architecture clean.
- Evaluator round 2 (separate agent): PASS — acceptance=4, correctness=4, boundaries=5,
  modularity=5, evidence=4, simplicity=4 => avg 4.3. 11/11 mutants killed (incl. round-1 survivor).
- Follow-ups fixed: sprint §1/§4 updated; stray blank line. Deferred: RootView routing test,
  handler rename, re-grant while backgrounded (BLOCKERS), resume flicker (BLOCKERS).
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/11

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 151 tests 0 failures (8
skipped), check-architecture clean; Evaluator PASS 4.3.

## 2026-12-01 — F011 README — COMPLETE
- Built: README.md — features + rules + MVP limits, build from source (XcodeGen, Team ID),
  Apple developer setup (4 App IDs, Family Controls + App Groups each, own-ID rename steps),
  Family Controls distribution entitlement request (one per bundle ID), device test steps for
  the "done when" + edge cases (full list → BLOCKERS), dev workflow + layout.
- Facts cross-checked against project.yml, entitlements, scripts, Log.swift, view strings
  (fixed: onboarding button text, log subsystem literal).
- Verify: `./scripts/verify.sh` exit 0 — 151 tests 0 failures (8 skipped); check-entitlements ok.
- Evaluator round 1 (separate agent): REVISE — acceptance=3, correctness=2, boundaries=5,
  modularity=5, evidence=3, simplicity=5 => avg 3.8. Behaviour claims were checked against
  strings, not code paths: Block now refuses only with no apps AND empty web list; Clear
  Selection mid-window leaves websites blocked; missing paid membership + Developer Mode;
  rename steps missed GROUP_ID in check-architecture.sh.
- Fixed all 4 + follow-ups (distribution capability/profile step, Console Info messages, exact
  "Save Schedule"/"Websites to block"/"Clear Selection", 5th test target, shield name fallback,
  both revoke screens); every new string re-grepped in FocusGuard/Views.
- Evaluator round 2 (separate agent): PASS — acceptance=5, correctness=4, boundaries=5,
  modularity=5, evidence=4, simplicity=5 => avg 4.7. Follow-up applied: "(outside a schedule
  window)" on the Block now OFF step. Deferred: rewrap long README lines.
- Phase 06 COMPLETE on simulator evidence. All 11 features COMPLETE. Requirement "done when"
  still needs the device checklist (BLOCKERS) once DEVELOPMENT_TEAM is set.
- PR: https://github.com/nimatrazmjo/focus-gaurd/pull/12

Evidence: `./scripts/verify.sh` exit 0 — BUILD SUCCEEDED (0 warnings), 151 tests 0 failures (8
skipped), check-architecture clean; README facts cross-checked by Evaluator; PASS 4.7.
