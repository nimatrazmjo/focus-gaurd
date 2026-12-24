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

/// The report is drawn by a separate system process; the spinner shows until it arrives.
/// If it never does (extension failed, Screen Time off), a hint appears after a few seconds.
struct UsageScreen: View {
    let report: AnyView
    @State private var showHint = false

    var body: some View {
        ScrollView {
            UsagePanel(report: report, showHint: showHint)
                .padding()
        }
        .navigationTitle("Screen time")
        .task {
            try? await Task.sleep(for: .seconds(10))
            showHint = true
        }
    }
}

/// Report cards (framed by the host) + notes (split from the ScrollView so evidence renders can draw it).
struct UsagePanel: View {
    let report: AnyView
    let showHint: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            report
            if showHint {
                Label("Still blank? Check that Screen Time is on in Settings, then reopen this screen.",
                      systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Text("Usage data stays on this iPhone. FocusGuard can't read or send it.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
