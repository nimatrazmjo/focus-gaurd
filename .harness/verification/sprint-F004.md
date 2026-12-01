# Sprint Contract — F004: web domains

Feature: F004 · Phase: 03 · Lane: single · Depends on: F002 (stacked) · Date: 2026-12-01

## 0. Lane ownership
single lane — N/A. Adds `Shared/WebDomainList.swift` (core) → solo.

## 1. Scope & Acceptance Criteria
`phases/PHASE-03-SELECTION-BLOCK.md` → F004; each [x] maps to WebDomainListTests / WebDomainsViewModelTests.

## 2. Edge cases
empty/whitespace, scheme/path/query/port/userinfo/trailing dot, uppercase, non-ASCII (IDN rejected),
label >63, leading/trailing hyphen, numeric TLD, no dot, duplicate after normalization, limit 50,
remove all → stays empty, corrupt storage → defaults, reset.

## 3. E2E
Device: blocking itself is F005. Editing UI keyboard/swipe on device.

## 4. Plan
WebDomainList (Shared) → WebDomainsViewModel → WebDomainsSection → HomeView/composition root → tests → renders.

## 5. Out of scope
Applying the filter (F005). IDN/punycode input (rejected with message; could add later).

## 6. Budget & fit
~8 files, ~450 lines (≈55% tests). New Shared surface: WebDomainList (load/save/normalize/adding).

## 7. Risks
50 cap is an assumption from ManagedSettings web limits; whether `facebook.com` covers
subdomains is device-unverified (defaults include m./l. explicitly).
