# Sprint Contract — F008: shield action (Close)

Feature: F008 · Phase: 05 · Lane: single · Depends on: F005 (stacked on F007) · Date: 2026-12-01

## 0. Lane ownership
single lane. Adds Shared/ShieldActionPolicy, Log.shield; edits ShieldActionExtension.
Built while F007 was in review (code only, committed locally); tracked/PR'd after F007 PASS + merge.

## 1. Scope & Acceptance Criteria
`phases/PHASE-05-SHIELDS.md` → F008; [x] items map to ShieldActionPolicyTests + build.

## 2. Edge cases
secondary button (never configured), iOS 26.4 submenu actions, unknown future actions, no `.defer`.

## 3. E2E
Device-only.

## 4. Plan
ShieldActionPolicy (Shared) → extension 3 overrides → tests.

## 5. Out of scope
Unlock / temporary allowance (explicitly excluded by the spec).

## 6. Budget & fit
4 files, ~90 lines (≈45% tests). New Shared surface: ShieldActionPolicy.

## 7. Risks
`.close` behaviour for web shields in Safari is device-unverified (closes the tab vs. shows the shield again).
