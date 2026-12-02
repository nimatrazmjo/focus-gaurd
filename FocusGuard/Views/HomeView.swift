import FamilyControls
import SwiftUI

/// Authorized home: status, Block now, schedule, app selection, web domains.
struct HomeView: View {
    @ObservedObject var selection: SelectionViewModel
    @ObservedObject var webDomains: WebDomainsViewModel
    @ObservedObject var blockNow: BlockNowViewModel
    @ObservedObject var schedule: ScheduleViewModel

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
                                  selection: $selection.selection)
        }
    }

    private func list(now: Date) -> some View {
        List {
            StatusSection(status: status(at: now))
            BlockNowSection(
                isBlocking: blockNow.isBlocking,
                errorMessage: blockNow.errorMessage,
                onToggle: { on in
                    blockNow.setBlocking(on, selection: selection.selection, webDomains: webDomains.domains)
                }
            )
            ScheduleSection(
                isEnabled: $schedule.isEnabled,
                start: $schedule.start,
                end: $schedule.end,
                summary: schedule.summary,
                hasChanges: schedule.hasChanges,
                errorMessage: schedule.errorMessage,
                onSave: schedule.save
            )
            AppSelectionSection(
                counts: selection.counts,
                onChoose: selection.presentPicker,
                onClear: selection.clear
            )
            WebDomainsSection(
                domains: webDomains.domains,
                draft: $webDomains.draft,
                errorMessage: webDomains.errorMessage,
                canAdd: webDomains.canAdd,
                isDefaultList: webDomains.isDefaultList,
                onAdd: webDomains.add,
                onDelete: webDomains.remove(atOffsets:),
                onReset: webDomains.resetToDefaults
            )
        }
    }

    /// Uses the SAVED schedule: an unsaved draft doesn't change what the system does.
    /// Targets use BlockPlan, the same test the monitor uses to skip an empty window.
    private func status(at date: Date) -> BlockStatus {
        BlockStatus(manualBlock: blockNow.isBlocking,
                    hasTargets: !BlockPlan(selection: selection.selection, webDomains: webDomains.domains).isEmpty,
                    schedule: schedule.saved, now: date, calendar: .autoupdatingCurrent)
    }

    private func retarget() {
        blockNow.targetsChanged(selection: selection.selection, webDomains: webDomains.domains)
    }
}

struct AppSelectionSection: View {
    let counts: SelectionViewModel.Counts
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
            Button(counts.isEmpty ? "Choose Apps" : "Change Selection", action: onChoose)
            if !counts.isEmpty {
                Button("Clear Selection", role: .destructive, action: onClear)
            }
        } header: {
            Text("Apps to block")
        } footer: {
            Text("iOS only lets FocusGuard block apps you pick here. Search for Facebook and Instagram and select them.")
        }
    }
}
