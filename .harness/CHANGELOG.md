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

## 2026-11-30 — F001 project foundation — IN REVIEW
- Built: XcodeGen project.yml (app + 3 extensions embedded), 4 entitlements files
  (family-controls + App Group), Shared skeleton (AppGroupStore, BlockManager, Schedule, Names, Log),
  extension principal-class stubs, scripts/verify.sh, scripts/check-architecture.sh,
  host-less FocusGuardTests target (10 simulator tests: AppGroupStore round-trip/missing/corrupt/
  type-mismatch/remove/overwrite, empty FamilyActivitySelection, Schedule codable, shared names).
- Evidence: `./scripts/verify.sh` → `** BUILD SUCCEEDED **` (0 warnings), `Executed 10 tests, with 0
  failures` (iPhone 17 Pro sim, iOS 26.2), `check-architecture: clean`. Broken assertion → verify exit 1.
  App bundle PlugIns/ has 3 .appex; ShieldAction Info.plist point id verified via plutil.
  Negative test: injected SwiftUI-in-Shared, ManagedSettings-in-Views, extra singleton → 3
  violations, exit 1; reverted → clean.
- Pending: separate Evaluator pass (PR review).
