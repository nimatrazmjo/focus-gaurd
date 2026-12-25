import SwiftUI

/// One usage report for Home, injected by the composition root.
struct UsageReportItem: Identifiable {
    let title: String
    let report: AnyView
    var id: String { title }
}

/// Screen time at the end of Home: week, today, apps. Last on purpose: reports load only when
/// scrolled to, and the blocking controls stay on top.
struct UsageSections: View {
    let items: [UsageReportItem]

    var body: some View {
        ForEach(items) { item in
            Section {
                item.report
            } header: {
                Text(item.title)
            } footer: {
                if item.id == items.last?.id {
                    Text("Screen time stays on this iPhone. FocusGuard can't see it.")
                }
            }
        }
    }
}
