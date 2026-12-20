import SwiftUI

/// Home row that opens the usage screen. A pushed screen, not inline: Home redraws every minute.
struct UsageSection: View {
    let report: AnyView

    var body: some View {
        Section {
            NavigationLink {
                UsageScreen(report: report)
            } label: {
                Label("Screen time this week", systemImage: "chart.bar.xaxis")
            }
        } footer: {
            Text("Daily usage compared with last week.")
        }
    }
}

/// The report is drawn by a separate system process; the spinner shows until it arrives.
struct UsageScreen: View {
    let report: AnyView

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    ProgressView("Loading usage…")
                    report
                }
                .frame(height: 460)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                Text("Usage data stays on this iPhone. FocusGuard can't read or send it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Screen time")
    }
}
