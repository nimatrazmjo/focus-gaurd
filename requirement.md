# Project: FocusGuard — iOS app that blocks Facebook and Instagram (apps + web)

## Goal
Build a native iOS app that lets the user block the Facebook and Instagram apps, plus facebook.com and instagram.com in browsers, using Apple's Screen Time API (FamilyControls, ManagedSettings, DeviceActivity). This is for blocking on my own device, so use `.individual` authorization.

## Constraints
- Swift 5.9+, SwiftUI, iOS 16.0 minimum deployment target. No third-party dependencies.
- Xcode project generated with XcodeGen (`project.yml`) so the targets, entitlements and App Group live in source, not in hand-edited pbxproj.
- Bundle ID root: `com.nimat.focusguard` (placeholder; keep it in one place in project.yml).
- App Group: `group.com.nimat.focusguard`. All shared state goes through it.
- Entitlement `com.apple.developer.family-controls` on the app AND every extension.
- Must run on a physical device; don't spend time making the simulator work.

## Targets
1. **FocusGuard** (main app)
2. **DeviceActivityMonitorExtension**: applies and clears shields on schedule start and end
3. **ShieldConfigurationExtension**: custom block screen (title, subtitle, icon, button label)
4. **ShieldActionExtension**: handles the primary/secondary button taps on the shield

## Key API facts (don't fight these)
- App blocking ONLY works with opaque `ApplicationToken`s from `FamilyActivityPicker`. You cannot block by bundle ID. The user must select Facebook and Instagram in the picker.
- Web blocking CAN use domain strings: `store.webContent.blockedByFilter = .specific([WebDomain(domain: "facebook.com"), ...])`. Hardcode facebook.com, instagram.com, m.facebook.com, fb.com, and l.instagram.com as defaults, and let the user add more.
- Persist `FamilyActivitySelection` by encoding it (it's Codable) into the App Group's UserDefaults. The extensions need to decode it.
- Use a named `ManagedSettingsStore(named: .focus)` so blocks can be cleared cleanly.
- Extensions have tight memory limits. Keep them small and do no heavy work.

## MVP features
1. Onboarding: explain what the app does, request authorization, handle denied/revoked states.
2. App picker: present `FamilyActivityPicker`, save the selection, and show the count of selected apps and categories.
3. Web domains: default list plus add/remove UI.
4. Block now: a toggle that applies or clears the shield immediately.
5. Schedule: daily start/end time using `DeviceActivityCenter.startMonitoring`. The monitor extension applies the shield at `intervalDidStart` and clears it at `intervalDidEnd`.
6. Custom shield screen with a "Close" primary action (`.close`). No "unlock" button for now.
7. Status screen: authorization state, active block, next scheduled window.

## Out of scope (for now)
Usage-threshold limits, Live Activities, widgets, iCloud sync, analytics, paywall.

## Architecture
- `Shared/` folder compiled into all targets: `AppGroupStore` (Codable read/write), `BlockManager` (apply/clear shields), `Schedule` model, `ManagedSettingsStore.Name` + `DeviceActivityName` extensions.
- Main app uses `@Observable` or `ObservableObject` view models. Keep views dumb.
- No singletons except a thin `AppGroupStore`.

## Working method
Build in phases. After each phase: make sure it compiles, list the files changed, list anything I have to do manually in Xcode or the developer portal, then STOP and wait for me to review the diff before continuing.

- **Phase 1:** project.yml with all 4 targets, entitlements files, App Group, Shared folder skeleton. Run `xcodegen` and confirm it builds.
- **Phase 2:** authorization flow and onboarding UI, with denied/revoked handling.
- **Phase 3:** FamilyActivityPicker, persisting the selection in the App Group, and "Block now" with ManagedSettings (apps and web domains).
- **Phase 4:** DeviceActivity schedule plus the monitor extension logic.
- **Phase 5:** shield configuration and shield action extensions.
- **Phase 6:** status screen, edge cases (selection empty, auth revoked mid-schedule, overlapping schedules), and a README with device testing steps.

## Done when
- On a real iPhone, after selecting FB/IG in the picker and tapping Block, both apps show the custom shield.
- facebook.com and instagram.com are blocked in Safari (and I'll manually verify Chrome).
- A scheduled window applies and clears blocks without the app being open.
- The README lists the Apple developer steps, including the Family Controls distribution entitlement request.

Start with Phase 1. Before writing code, briefly confirm the plan and flag anything in this spec that's wrong or outdated for the current iOS SDK.


