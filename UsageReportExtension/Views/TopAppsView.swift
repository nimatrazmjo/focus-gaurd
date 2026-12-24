import SwiftUI

/// Top apps this week so far vs the same days last week. Generic over the key + its name view
/// so evidence renders can use strings (app tokens only exist on device).
struct TopAppsView<Key: Hashable, Name: View>: View {
    let top: TopUsage<Key>
    let name: (Key) -> Name

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Top apps this week")
                    .font(.headline)
                Text("Change: finished days vs the same days last week")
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
        .padding()
        .background(.background)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)   // the host frame is fixed: keep it from clipping
    }

    private func row(rank: Int, _ entry: TopUsage<Key>.Entry) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(rank)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 16, alignment: .trailing)
            name(entry.key)
                .lineLimit(1)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(UsageFormat.duration(entry.thisWeek))
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                Text(comparison(entry))
                    .font(.caption)
                    .foregroundStyle(color(entry))
                    .accessibilityLabel(spokenComparison(entry))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func comparison(_ entry: TopUsage<Key>.Entry) -> String {
        if let delta = entry.delta, let before = entry.lastWeekSameDays {
            return "\(UsageFormat.delta(delta)) · \(UsageFormat.duration(entry.thisWeekCompleted)) vs \(UsageFormat.duration(before))"
        }
        return entry.isNewThisWeek ? "new this week" : "last week \(UsageFormat.duration(entry.lastWeekTotal))"
    }

    private func spokenComparison(_ entry: TopUsage<Key>.Entry) -> String {
        if let delta = entry.delta, let before = entry.lastWeekSameDays {
            return "\(UsageFormat.spokenDelta(delta)): \(UsageFormat.duration(entry.thisWeekCompleted)) on finished days versus \(UsageFormat.duration(before)) on the same days last week"
        }
        return comparison(entry)
    }

    /// Less screen time is the goal: down is good, up is a warning, ~0% is neutral.
    private func color(_ entry: TopUsage<Key>.Entry) -> Color {
        guard let delta = entry.delta, !UsageFormat.isFlat(delta) else { return .secondary }
        return delta > 0 ? .orange : .green
    }
}
