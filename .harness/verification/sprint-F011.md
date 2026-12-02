# Sprint Contract — F011: README

Feature: F011 · Phase: 06 · Lane: single · Depends on: F010 (stacked) · Date: 2026-12-01

## 0. Lane ownership
single lane. Written BEFORE the README. Adds README.md only (+ tracking).

## 1. Scope & Acceptance Criteria
`phases/PHASE-06-STATUS-EDGES-DOCS.md` → F011. Each item → a README section; facts cross-checked
against project.yml (bundle ids, DEVELOPMENT_TEAM, deployment target), entitlements files,
scripts/ (commands, simulator default), DECISIONS (behaviour notes).

## 2. Edge cases
Applicable: reader with a different Apple team (bundle root + App Group rename), no distribution
entitlement yet (dev-only), simulator limits. N/A: code paths (docs only).

## 3. E2E
N/A — documentation; the device steps it describes are the BLOCKERS checklist.

## 4. Plan
Write README → verify every fact by grep → verify.sh → PR → evaluator.

## 5. Out of scope
App Store listing, privacy policy, CI setup, screenshots of device UI (no device yet).

## 6. Budget & fit
1 file, ~200 lines. Neighbors matched: requirement.md tone; .harness SESSION-CHECKLIST commands.

## 7. Risks
Apple portal wording/URLs change over time — README names the pages, links the request form.
