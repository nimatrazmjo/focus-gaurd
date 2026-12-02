import SwiftUI

struct ScheduleSection: View {
    @Binding var isEnabled: Bool
    @Binding var start: Date
    @Binding var end: Date
    let summary: String
    let hasChanges: Bool
    let errorMessage: String?
    let onSave: () -> Void

    var body: some View {
        Section {
            Toggle("Daily schedule", isOn: $isEnabled)
            if isEnabled {
                DatePicker("Start", selection: $start, displayedComponents: .hourAndMinute)
                DatePicker("End", selection: $end, displayedComponents: .hourAndMinute)
            }
            Text(summary)
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            Button("Save Schedule", action: onSave)
                .disabled(!hasChanges)
        } header: {
            Text("Schedule")
        } footer: {
            Text("Blocks the selected apps and websites every day during this window, even when FocusGuard is closed.")
        }
    }
}
