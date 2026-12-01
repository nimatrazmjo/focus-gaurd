import SwiftUI

/// Read-only summary at the top of Home: access, what is blocked now, next scheduled window.
struct StatusSection: View {
    let status: BlockStatus

    var body: some View {
        Section {
            LabeledContent("Screen Time access") {
                Label("Allowed", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
            Label(status.activeText,
                  systemImage: status.isBlocking ? "shield.lefthalf.filled" : "shield.slash")
                .foregroundStyle(status.isBlocking ? .red : .secondary)
            LabeledContent("Next window", value: status.nextWindowText)
        } header: {
            Text("Status")
        }
    }
}
