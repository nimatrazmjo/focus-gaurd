import Charts
import SwiftUI

/// This week vs last week: headline + grouped bars per weekday. Plain Shared model in, so the
/// test bundle can render it with fixtures (the real report is blank in the simulator).
struct WeekComparisonView: View {
    let comparison: UsageComparison

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if comparison.hasData {
                WeekHeadline(comparison: comparison)
                WeekChart(comparison: comparison)
                    .frame(minHeight: 160, maxHeight: 240)   // gives way to text, never the reverse
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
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
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)   // the host frame is fixed: keep it from clipping
    }

    private var caption: String {
        var parts = ["Lighter bar: today so far."]
        if let average = comparison.lastWeekAverage {
            parts.insert("Dashed line: last week's daily average (\(UsageFormat.duration(average))).", at: 0)
        }
        return parts.joined(separator: " ")
    }
}

/// "Daily average this week 3h" (all completed days) + like-for-like change vs last week
/// + today so far vs the same day last week.
struct WeekHeadline: View {
    let comparison: UsageComparison

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let average = comparison.thisWeekCompletedAverage {
                Text("Daily average this week")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(UsageFormat.duration(average))
                        .font(.largeTitle.bold())
                    // Only beside the number when it compares every completed day; otherwise the
                    // subline carries it, so "5h ↑200%" can't read as "5h is +200%".
                    if let delta = comparison.delta, isFullyPaired {
                        Text(UsageFormat.delta(delta))
                            .font(.headline)
                            .foregroundStyle(Self.color(for: delta))
                            .accessibilityLabel(UsageFormat.spokenDelta(delta))
                    }
                }
                if let line = comparisonLine {
                    sublineText(line)
                        .font(.footnote)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel(subline(line, spoken: true))
                }
            } else {
                // First day of the week (or no completed day with data): today is all there is.
                Text("Today so far")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(UsageFormat.duration(comparison.today.thisWeek ?? 0))
                    .font(.largeTitle.bold())
            }
            if !todayLine.isEmpty {
                Text(todayLine)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Less screen time is the goal: down is good, up is a warning, ~0% is neutral.
    static func color(for delta: Double) -> Color {
        UsageFormat.isFlat(delta) ? .secondary : delta > 0 ? .orange : .green
    }

    /// The change compares only days with data in both weeks; say so when that isn't every day.
    private var comparisonLine: String? {
        guard comparison.delta != nil, let before = comparison.lastWeekSameSpanAverage,
              let now = comparison.thisWeekAverage else { return nil }
        if isFullyPaired {
            return "vs \(UsageFormat.duration(before)) on the same days last week"
        }
        let days = comparison.pairedDayCount == 1 ? "1 day" : "\(comparison.pairedDayCount) days"
        return "\(UsageFormat.duration(now)) vs \(UsageFormat.duration(before)) on the \(days) both weeks have data"
    }

    /// Delta (colored) + explanation as one wrapping Text when the delta isn't beside the number.
    private func sublineText(_ line: String) -> Text {
        let rest = Text(line).foregroundColor(.secondary)
        guard let delta = comparison.delta, !isFullyPaired else { return rest }
        return Text(UsageFormat.delta(delta) + " ").foregroundColor(Self.color(for: delta)) + rest
    }

    private func subline(_ line: String, spoken: Bool) -> String {
        guard let delta = comparison.delta, !isFullyPaired else { return line }
        return UsageFormat.spokenDelta(delta) + ", " + line
    }

    private var isFullyPaired: Bool { comparison.pairedDayCount == comparison.completedDayCount }

    private var todayLine: String {
        let hasAverage = comparison.thisWeekCompletedAverage != nil
        var parts: [String] = []
        if hasAverage { parts.append("Today so far \(UsageFormat.duration(comparison.today.thisWeek ?? 0))") }
        if let last = comparison.today.lastWeek { parts.append("last \(comparison.today.symbol) \(UsageFormat.duration(last))") }
        return parts.joined(separator: " · ").capitalizedFirst
    }
}

private extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

/// Grouped bars per weekday (locale order): last week gray, this week accent, today lighter
/// ("so far"), future days empty; dashed line = last week's daily average.
struct WeekChart: View {
    let comparison: UsageComparison

    static let lastWeek = "Last week"
    static let thisWeek = "This week"

    private struct Bar: Identifiable {
        let id: String
        let day: String
        let week: String
        let hours: Double
        let isTodaySoFar: Bool
        let spoken: String
    }

    private var bars: [Bar] {
        comparison.days.flatMap { day -> [Bar] in
            var bars: [Bar] = []
            if let last = day.lastWeek {
                bars.append(Bar(id: "\(day.weekday)-last", day: day.symbol, week: Self.lastWeek, hours: last / 3600,
                                isTodaySoFar: false, spoken: UsageFormat.duration(last)))
            }
            if let this = day.thisWeek {
                bars.append(Bar(id: "\(day.weekday)-this", day: day.symbol, week: Self.thisWeek, hours: this / 3600,
                                isTodaySoFar: day.isToday,
                                spoken: UsageFormat.duration(this) + (day.isToday ? " so far" : "")))
            }
            return bars
        }
    }

    var body: some View {
        Chart {
            ForEach(bars) { bar in
                BarMark(x: .value("Day", bar.day), y: .value("Hours", bar.hours))
                    .foregroundStyle(by: .value("Week", bar.week))
                    .position(by: .value("Week", bar.week))
                    .opacity(bar.isTodaySoFar ? 0.55 : 1)
                    .accessibilityLabel("\(bar.day), \(bar.week)")
                    .accessibilityValue(bar.spoken)
            }
            if let average = comparison.lastWeekAverage {
                RuleMark(y: .value("Last week's daily average", average / 3600))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .foregroundStyle(Color.secondary)
                    .accessibilityLabel("Last week's daily average")
                    .accessibilityValue(UsageFormat.duration(average))
            }
        }
        .chartForegroundStyleScale([Self.lastWeek: Color.gray.opacity(0.45), Self.thisWeek: Color.accentColor])
        .chartXScale(domain: comparison.days.map(\.symbol))   // future days keep their slot
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let hours = value.as(Double.self) { Text(UsageFormat.duration(hours * 3600)) }
                }
            }
        }
    }
}
