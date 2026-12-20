# PRODUCT — the vision

**FocusGuard** — native iOS app that blocks the Facebook + Instagram apps and facebook.com /
instagram.com in browsers, on the owner's own iPhone, using Apple's Screen Time API
(FamilyControls `.individual`, ManagedSettings, DeviceActivity).

- **Problem**: compulsive social-media use; existing blockers are generic or easy to bypass.
- **Core idea**: one tap "Block now" + a daily schedule window that applies/clears shields even
  when the app is closed (DeviceActivityMonitor extension), with a custom shield screen.
- **MVP** (source: `/requirement.md`): onboarding + authorization (denied/revoked handling),
  FamilyActivityPicker selection persisted in the App Group, web-domain list (defaults + user
  edits), Block-now toggle, daily schedule, custom shield (Close only), status screen.
- **Usage insights (Phase 08)**: on-device Screen Time chart — daily usage this week vs last
  week, today by hour, top apps — drawn by a sandboxed DeviceActivityReport extension; the
  numbers never leave the report process.
- **Out of scope (now)**: usage-threshold limits, Live Activities, widgets, iCloud sync,
  analytics/telemetry (data leaving the device), paywall, unlock button.
- **Done when**: on a real iPhone FB/IG apps show the custom shield after Block; facebook.com +
  instagram.com blocked in Safari (Chrome verified manually); a scheduled window applies and
  clears blocks with the app closed; README lists Apple developer steps incl. Family Controls
  distribution entitlement request.
