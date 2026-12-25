import FamilyControls
import SwiftUI

/// Authorized home: status, Block now, schedule, app selection, web domains, screen time.
struct HomeView: View {
    @ObservedObject var selection: SelectionViewModel
    @ObservedObject var webDomains: WebDomainsViewModel
    @ObservedObject var blockNow: BlockNowViewModel
    @ObservedObject var schedule: ScheduleViewModel
    /// Injected by the composition root so Views never import DeviceActivity (layer rule 4).
    let usageReports: [UsageReportItem]

    var body: some View {
        NavigationStack {
            // TimelineView wraps the whole List: wrapping one Section stops List splitting it into rows.
            TimelineView(.everyMinute) { context in
                list(now: context.date)
            }
            .navigationTitle("FocusGuard")
            .onChange(of: selection.selection) { _ in retarget() }
            .onChange(of: webDomains.domains) { _ in retarget() }
            .familyActivityPicker(isPresented: $selection.isPickerPresented,
                                  selection: Binding(get: { selection.selection }, set: selection.update))
        }
    }

    private func list(now: Date) -> some View {
        List {
            StatusSection(status: status(at: now))
            BlockNowSection(
                isBlocking: blockNow.isActive(at: now),
                lockedUntilText: blockNow.lockedUntil.flatMap { $0 > now ? dateText($0) : nil },
                errorMessage: blockNow.errorMessage,
                endText: { days, date in BlockLock.end(days: days, from: date, calendar: .autoupdatingCurrent).map(dateText) ?? "" },
                onStart: { days in
                    blockNow.start(days: days, selection: selection.selection, webDomains: webDomains.domains)
                },
                onStop: { blockNow.stop(selection: selection.selection, webDomains: webDomains.domains) }
            )
            ScheduleSection(
                isEnabled: $schedule.isEnabled,
                start: $schedule.start,
                end: $schedule.end,
                summary: schedule.summary,
                hasChanges: schedule.hasChanges,
                errorMessage: schedule.errorMessage,
                isLocked: schedule.lockedUntil != nil,
                onSave: schedule.save
            )
            AppSelectionSection(
                counts: selection.counts,
                isLocked: selection.isLocked,
                errorMessage: selection.errorMessage,
                onChoose: selection.presentPicker,
                onClear: selection.clear
            )
            WebDomainsSection(
                domains: webDomains.domains,
                draft: $webDomains.draft,
                errorMessage: webDomains.errorMessage,
                canAdd: webDomains.canAdd,
                isDefaultList: webDomains.isDefaultList,
                isLocked: webDomains.isLocked,
                onAdd: webDomains.add,
                onDelete: webDomains.remove(atOffsets:),
                onReset: webDomains.resetToDefaults
            )
            UsageSections(items: usageReports)
        }
    }

    /// Uses the SAVED schedule: an unsaved draft doesn't change what the system does.
    /// Targets use BlockPlan, the same test the monitor uses to skip an empty window.
    private func status(at date: Date) -> BlockStatus {
        BlockStatus(manualBlock: blockNow.isActive(at: date), manualUntil: blockNow.lockedUntil,
                    hasTargets: !BlockPlan(selection: selection.selection, webDomains: webDomains.domains).isEmpty,
                    schedule: schedule.saved, now: date, calendar: .autoupdatingCurrent)
    }

    private func dateText(_ date: Date) -> String {
        BlockNowViewModel.dateText(date, calendar: .autoupdatingCurrent)
    }

    private func retarget() {
        blockNow.targetsChanged(selection: selection.selection, webDomains: webDomains.domains)
    }
}

struct AppSelectionSection: View {
    let counts: SelectionViewModel.Counts
    var isLocked = false
    var errorMessage: String?
    let onChoose: () -> Void
    let onClear: () -> Void

    var body: some View {
        Section {
            if counts.isEmpty {
                Label("Nothing selected yet. Choose Facebook and Instagram.", systemImage: "exclamationmark.circle")
                    .foregroundStyle(.secondary)
            } else {
                LabeledContent("Apps", value: "\(counts.apps)")
                LabeledContent("Categories", value: "\(counts.categories)")
                if counts.webDomains > 0 {
                    LabeledContent("Websites (from picker)", value: "\(counts.webDomains)")
                }
            }
            Button(counts.isEmpty ? "Choose Apps" : isLocked ? "Add Apps" : "Change Selection", action: onChoose)
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            if !counts.isEmpty && !isLocked {
                Button("Clear Selection", role: .destructive, action: onClear)
            }
        } header: {
            Text("Apps to block")
        } footer: {
            Text("iOS only lets FocusGuard block apps you pick here. Search for Facebook and Instagram and select them.")
        }
    }
}
