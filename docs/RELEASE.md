# Releasing FocusGuard to the App Store

The usual App Store flow, plus one Screen Time–specific gate: **Apple must approve the Family
Controls (Distribution) entitlement** before any TestFlight/App Store build can work. Start
step 1 first, it takes the longest.

## 1. Family Controls (Distribution) entitlement — start first
The current entitlement only works for development builds.

1. Request it at <https://developer.apple.com/contact/request/family-controls-distribution>.
2. Submit one request **per bundle ID**:
   - `com.nimat.focusguard` (app)
   - `com.nimat.focusguard.monitor` (DeviceActivityMonitor extension)
   - `com.nimat.focusguard.shieldconfig` (ShieldConfiguration extension)
   - `com.nimat.focusguard.shieldaction` (ShieldAction extension)
   - `com.nimat.focusguard.usagereport` (DeviceActivityReport extension, since 1.1)
3. Approval takes days to weeks. After approval, confirm each ID shows **Family Controls
   (Distribution)** under Certificates, Identifiers & Profiles › Identifiers.

## 2. App Store Connect setup
1. <https://appstoreconnect.apple.com> › Apps › **+** › New App: iOS, name, bundle ID
   `com.nimat.focusguard`, SKU.
2. **App Privacy**: Screen Time apps must not collect data → **Data Not Collected**
   (if FocusGuard still collects nothing).
3. **Privacy Policy URL**: required. A short page stating no data leaves the device is enough.
4. Category (Productivity), age rating, description, keywords, support URL.
5. **Screenshots**: 6.9" iPhone required (1320×2868), e.g. from an iPhone 17 Pro Max.

## 3. Build
1. In `project.yml` set `MARKETING_VERSION` (e.g. `1.0.0`) and bump `CURRENT_PROJECT_VERSION`
   for every upload.
2. `xcodegen generate` → open `FocusGuard.xcodeproj` → destination **Any iOS Device** →
   **Product › Archive**.
3. Organizer › **Distribute App › App Store Connect › Upload** (automatic signing creates the
   distribution profiles once the entitlement is approved). To gate it first, **Export** the
   App Store build and run `./scripts/check-release.sh path/to/FocusGuard.ipa`: it checks the
   signed entitlements, privacy manifest and version of the app, `PlugIns/*` and `Extensions/*`
   (5 bundles; the usage report must have no App Group).

## 4. TestFlight (recommended)
Once the build is processed, install it via TestFlight and re-run the device checklist in
`README.md`. Distribution signing must work in all four extensions too.

## 5. Submit for review
1. Attach the build to the version → **Add for Review › Submit**.
2. **App Review notes** (important for this app):
   - Requires a real device and Screen Time access.
   - Test with a **1-day** lock.
   - While a lock runs, deleting apps is intentionally blocked. Turning off FocusGuard's
     access in **Settings › Screen Time** removes the blocks at any time.
3. Common rejections: unclear purpose, lock copy that over-promises (fixed in #19), missing
   privacy policy.

## 6. Release
After approval, release manually or automatically from App Store Connect.

## Pre-release checklist
- [ ] Family Controls (Distribution) approved for all 5 bundle IDs
- [ ] `./scripts/check-release.sh` ok on the exported IPA
- [ ] Privacy policy URL live
- [ ] `PrivacyInfo.xcprivacy` privacy manifest added
- [ ] Version/build numbers set in `project.yml`
- [ ] `./scripts/verify.sh` green on `main`
- [ ] TestFlight build passes the README device checklist
- [ ] Screenshots + App Review notes ready
