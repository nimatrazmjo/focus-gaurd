# Sprint Contract — F018: release 1.1

Feature: F018 · Phase: 08 · Lane: single · Depends on: F015–F017 (PRs #42–#44, stacked) · Date: 2026-12-24

## 1. Scope & Acceptance
`phases/PHASE-08-USAGE-INSIGHTS.md` → F018. Map:
- version 1.1 / build 5 → project.yml.
- codesign app + PlugIns/* + Extensions/* → new `scripts/check-release.sh <ipa|app>` (entitlements,
  privacy manifest, one version across 5 bundles; usage report must have no App Group).
- privacy re-check → PrivacyInfo.xcprivacy in all 5 bundles (no tracking, no collected data);
  docs/PRIVACY.md + metadata say usage data stays in the sandboxed report extension.
- distribution entitlement for .usagereport → USER (Apple portal) → F018 BLOCKED until granted.

## 2. Edge cases
Unsigned build, IPA vs .app input, report extension wrongly given an App Group, bundle count ≠ 5,
mismatched versions.

## 3. E2E
Real check = exported App Store IPA after the entitlement is granted (user). Script proven on an
ad-hoc signed copy of the device build (good + 2 faults).

## 4. Out of scope
Upload, App Store Connect edits (user actions).
