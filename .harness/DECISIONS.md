# DECISIONS — decision log

Indexes the architecture ADRs (`architecture/decisions/`) and records lighter decisions that
don't need a full ADR. Don't relitigate a decision here without a new one that supersedes it.

## Format
```
DEC-00N (<YYYY-MM-DD>): <decision, stated plainly>. — <why> [ADR-XXXX if applicable]
```

<!-- decisions go below -->

- 2026-11-30 — ObservableObject (not @Observable): @Observable needs iOS 17; min target is 16.0.
- 2026-11-30 — Swift 5 language mode (SWIFT_VERSION 5.0) on Xcode 27 toolchain: avoids Swift 6 strict-concurrency churn with Screen Time API types.
- 2026-11-30 — "Full suite" = unsigned generic-iOS build + check-architecture (scripts/verify.sh). Screen Time APIs need a device; no unit-test target yet (open question).
- 2026-11-30 — Bundle ids: root, .monitor, .shieldconfig, .shieldaction (from BUNDLE_ID_ROOT in project.yml).
