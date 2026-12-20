import SwiftUI

/// Week comparison summary. Plain Shared model in, so the test bundle can render it with fixtures.
struct WeekComparisonView: View {
    let comparison: UsageComparison

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if comparison.hasData {
                Text("Today so far")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(UsageFormat.duration(comparison.today.thisWeek ?? 0))
                    .font(.largeTitle.bold())
                if let last = comparison.today.lastWeek {
                    Text("Last \(comparison.today.symbol): \(UsageFormat.duration(last))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("No Screen Time data yet")
                    .font(.headline)
                Text("Usage shows here once iOS has recorded some.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
        .background(.background)
    }
}
