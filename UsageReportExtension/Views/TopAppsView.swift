import SwiftUI

/// Top apps this week so far vs the same days last week. Generic over the key + its name view
/// so evidence renders can use strings (app tokens only exist on device).
struct TopAppsView<Key: Hashable, Name: View>: View {
    let top: TopUsage<Key>
    let name: (Key) -> Name
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if top.entries.contains(where: { showsDelta($0) }) {
                Text("Arrows compare full days only, not today.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if top.entries.isEmpty {
                Text("No app usage recorded this week yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(top.entries.enumerated()), id: \.offset) { index, entry in
                    row(rank: index + 1, entry)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.vertical, 8)   // the host adds the side margins
        .background(Color(.secondarySystemGroupedBackground))   // same as Home's list rows
    }

    private func row(rank: Int, _ entry: TopUsage<Key>.Entry) -> some View {
        let large = typeSize.isAccessibilitySize   // large text: time and change go under the name
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                           : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(rank)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(minWidth: 16, alignment: .trailing)
            layout {
                name(entry.key)
                    .lineLimit(large ? 2 : 1)
                if !large { Spacer(minLength: 8) }
                VStack(alignment: large ? .leading : .trailing, spacing: 2) {
                    Text(UsageFormat.duration(entry.thisWeek))
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                    comparison(entry)
                        .font(.caption)
                        .multilineTextAlignment(large ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel(spokenComparison(entry))
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Under a minute before today: "↓100%" beside today's time would contradict itself.
    private func showsDelta(_ entry: TopUsage<Key>.Entry) -> Bool {
        entry.delta != nil && entry.thisWeekCompleted >= 60
    }

    private func comparison(_ entry: TopUsage<Key>.Entry) -> Text {
        if showsDelta(entry), let delta = entry.delta, let before = entry.lastWeekSameDays {
            return WeekHeadline.deltaText(delta).fontWeight(.semibold)
                + Text(" · \(UsageFormat.duration(entry.thisWeekCompleted)) vs \(UsageFormat.duration(before))").foregroundColor(.secondary)
        }
        return Text(plainComparison(entry)).foregroundColor(.secondary)
    }

    private func plainComparison(_ entry: TopUsage<Key>.Entry) -> String {
        if entry.isNewThisWeek { return "new this week" }
        let last = "last week \(UsageFormat.duration(entry.lastWeekTotal))"
        return entry.delta != nil ? "only today · \(last)" : last
    }

    private func spokenComparison(_ entry: TopUsage<Key>.Entry) -> String {
        if showsDelta(entry), let delta = entry.delta, let before = entry.lastWeekSameDays {
            return "\(UsageFormat.spokenDelta(delta)): \(UsageFormat.duration(entry.thisWeekCompleted)) on finished days versus \(UsageFormat.duration(before)) on the same days last week"
        }
        return plainComparison(entry)
    }
}
