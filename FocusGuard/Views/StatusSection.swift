import SwiftUI

/// Read-only summary at the top of Home: access, what is blocked now, next scheduled window.
struct StatusSection: View {
    let status: BlockStatus

    var body: some View {
        Section {
            // Plain HStack: a Label inside LabeledContent renders as an oversized row in List.
            HStack {
                Text("Screen Time access")
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Allowed")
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
