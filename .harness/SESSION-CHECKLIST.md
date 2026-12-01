# SESSION-CHECKLIST — Session Bootstrap (tool-neutral)

Quick reference for any coding agent. `AGENTS.md` is the full, canonical contract; this is the
checklist you run every session.

## On session start (in order)
1. Read `PROJECT_STATE.md` — the master file. Where we are.
2. Read `LANES.md` — the lanes, the claim ledger, the integration queue. Know which lane you
   are (or that you are the single default lane, `MAX_LANES=1`).
3. Read your lane's `CURRENT_TASK.md` — the one feature + its exact next step.
4. Read `ROADMAP.md` — the feature list + statuses + deps + the parallel plan.
5. Read the active phase file under `phases/` — acceptance criteria.
6. Read `DECISIONS.md` + `BLOCKERS.md`.
7. Run `init` (see `scripts/SCRIPTS.md`) to confirm a clean baseline.
8. **Inspect the actual code.** Never trust the tracking files blindly — the codebase is
   the truth for what exists. If they disagree, correct the tracking files and note it in
   `CHANGELOG.md`.

## The one rule you break most often
Work the ONE feature your lane has `IN PROGRESS`. Evidence before you move on. Don't "quickly
also add" the next thing, and never touch a feature another lane claimed in `LANES.md`.

## Where things live
| I need to know... | Read |
|---|---|
| Where the project is right now | `PROJECT_STATE.md` (master) |
| Which lanes exist / what's claimed / the queue | `LANES.md` |
| What to do next | my lane's `CURRENT_TASK.md` |
| The whole feature list + status + deps + parallel plan | `ROADMAP.md` |
| How lanes are spawned/claimed and merged | `loops/parallel-loop.md`, `loops/integration-loop.md` |
| Acceptance for the current feature | the active `phases/PHASE-XX-*.md` |
| What's been shipped | `CHANGELOG.md` |
| What's decided (don't relitigate) | `DECISIONS.md` (+ `architecture/decisions/` ADRs) |
| What's stuck | `BLOCKERS.md` |
| Why / for whom | `product/PRODUCT.md`, `product/PERSONAS.md` |
| How it's structured / the data shape | `architecture/ARCHITECTURE.md`, `DATA_MODEL.md` |
| What I may import | `rules/layer-boundaries.md` |
| What's off-limits now | `rules/scope-guard.md` |
| How I prove it works | `verification/evaluator-rubric.md`, `acceptance-evidence.md` |
| The edge cases I must cover | `verification/edge-cases.md` |
| What to do when state is abnormal | `loops/failure-modes.md` |

## Commands
Toolchain: Xcode 27+, XcodeGen (`brew install xcodegen`). Screen Time APIs need a real device; automated checks are compile + boundaries.

| Action | Command |
|---|---|
| Install | `brew install xcodegen` |
| Dev server | `xcodegen generate && open FocusGuard.xcodeproj` → run on physical iPhone |
| Typecheck | `./scripts/verify.sh` (compile = typecheck) |
| Lint | n/a (no third-party linters) |
| Test (full suite) | `./scripts/verify.sh` (build + simulator unit tests + boundaries) |
| E2E | n/a — manual device checklist (README, from F011); Screen Time cannot run in simulator/CI |
| Build | `./scripts/verify.sh` |
| Verify baseline | `./scripts/init.sh` (install + build + typecheck + lint + full test + check-architecture + e2e smoke) |
| Check boundaries | `./scripts/check-architecture.sh` (`scripts/check-architecture.sh`) |
| Progress % | see `scripts/SCRIPTS.md` → progress-counter |
| Lane (worktree) ops | `lane claim\|list\|release\|remove` (`scripts/SCRIPTS.md` → lane; parallel mode) |
| Integrate queued lanes | `integrate` (`scripts/SCRIPTS.md` → integrate; parallel mode) |

## Current target
Phase 01 — Foundation. Feature F001. Details in `CURRENT_TASK.md`.

## Before you stop
`AGENTS.md` → Session-completion protocol, then `state/clean-state-checklist.md`.
