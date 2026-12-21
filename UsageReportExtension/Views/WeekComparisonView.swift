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
                    .frame(height: 240)
                Text("Lighter bar: today so far.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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

/// "Daily average this week 3h ↓25%" (like for like) + today so far vs the same day last week.
struct WeekHeadline: View {
    let comparison: UsageComparison

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let average = comparison.delta != nil ? comparison.thisWeekAverage : comparison.thisWeekCompletedAverage {
                Text("Daily average this week")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(UsageFormat.duration(average))
                        .font(.largeTitle.bold())
                    if let delta = comparison.delta {
                        // Less screen time is the goal: down is good.
                        Text(UsageFormat.delta(delta))
                            .font(.headline)
                            .foregroundStyle(delta > 0 ? Color.orange : Color.green)
                    }
                }
                if comparison.delta != nil, let before = comparison.lastWeekSameSpanAverage {
                    Text("vs \(UsageFormat.duration(before)) on the same days last week")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Text(todayLine)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            } else {
                // First day of the week (or no completed day with data): today is all there is.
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
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var todayLine: String {
        let today = "Today so far \(UsageFormat.duration(comparison.today.thisWeek ?? 0))"
        guard let last = comparison.today.lastWeek else { return today }
        return today + " · last \(comparison.today.symbol) \(UsageFormat.duration(last))"
    }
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
                    .annotation(position: .top, alignment: .leading) {
                        Text("Last week avg \(UsageFormat.duration(average))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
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
