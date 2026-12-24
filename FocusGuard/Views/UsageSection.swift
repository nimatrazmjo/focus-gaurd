import SwiftUI

/// Home row that opens the usage screen. A pushed screen, not inline: Home redraws every minute.
struct UsageSection: View {
    let report: AnyView

    var body: some View {
        Section {
            NavigationLink {
                UsageScreen(report: report)
            } label: {
                Label("Screen time", systemImage: "chart.bar.xaxis")
            }
        } footer: {
            Text("This week vs last week, today by hour, and top apps.")
        }
    }
}

/// The report is drawn by a separate system process and takes every touch in its area, so it
/// can't sit in a ScrollView here; it fills the screen and scrolls inside itself.
struct UsageScreen: View {
    let report: AnyView

    var body: some View {
        UsagePanel(report: report)
            .padding()
            .navigationTitle("Screen time")
            .navigationBarTitleDisplayMode(.inline)   // nothing scrolls here to collapse a large title
    }
}

/// Report (fills the free space) + privacy note.
struct UsagePanel: View {
    let report: AnyView

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            report
            Text("Stays on this iPhone. FocusGuard can't see it.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
