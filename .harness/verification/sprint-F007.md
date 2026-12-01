# Sprint Contract — F007: custom shield configuration

Feature: F007 · Phase: 05 · Lane: single · Depends on: F005 (stacked) · Date: 2026-12-01

## 0. Lane ownership
single lane. Adds Shared/ShieldContent; edits ShieldConfigurationExtension.

## 1. Scope & Acceptance Criteria
`phases/PHASE-05-SHIELDS.md` → F007; [x] items map to ShieldContentTests (text) + build (overrides compile against ManagedSettingsUI).

## 2. Edge cases
nil / blank / whitespace names, very long names (truncate at 40), no "unlock" wording.

## 3. E2E
Device-only: shields are rendered by the system.

## 4. Plan
ShieldContent (Shared) → extension overrides + ShieldConfiguration builder → tests.

## 5. Out of scope
Button handling (F008); per-target theming; localization.

## 6. Budget & fit
3 files, ~150 lines (≈45% tests). New Shared surface: ShieldContent.

## 7. Risks
UIColor/blur choices only verifiable on device; Application.localizedDisplayName may be nil in
extensions (fallback covers it).
