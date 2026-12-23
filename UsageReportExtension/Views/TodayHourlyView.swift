import Charts
import SwiftUI

/// Today by hour: 24 bars, past hours accent, current hour faded ("so far"), future empty.
struct TodayHourlyView: View {
    let hours: UsageHours

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Today by hour")
                    .font(.headline)
                if hours.hasData {
                    Text(summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
            if hours.hasData {
                HourChart(hours: hours)
                    .frame(minHeight: 110, maxHeight: 160)
                if hours.hours[hours.currentHour].duration != nil {
                    Text("Faded bar: this hour so far.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("No usage recorded today yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
        .background(.background)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)   // the host frame is fixed: keep it from clipping
    }

    private var summary: String {
        var text = "\(UsageFormat.duration(hours.total)) so far"
        if let peak = hours.peak, let duration = peak.duration {
            text += " · busiest \(HourChart.label(peak.hour)) (\(UsageFormat.duration(duration)))"
        }
        return text
    }
}

struct HourChart: View {
    let hours: UsageHours

    /// "12 AM" / "6 PM" in the user's locale ("00" / "18" in 24-hour locales).
    static func label(_ hour: Int, calendar: Calendar = .autoupdatingCurrent) -> String {
        let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date()
        return date.formatted(.dateTime.hour())
    }

    var body: some View {
        Chart {
            ForEach(hours.hours.filter { $0.duration != nil }, id: \.hour) { hour in
                BarMark(x: .value("Hour", hour.hour), y: .value("Minutes", (hour.duration ?? 0) / 60))
                    .foregroundStyle(Color.accentColor)
                    .opacity(hour.isCurrent ? 0.55 : 1)
                    .accessibilityLabel(Self.label(hour.hour))
                    .accessibilityValue(UsageFormat.duration(hour.duration ?? 0) + (hour.isCurrent ? " so far" : ""))
            }
        }
        .chartXScale(domain: -0.5...23.5)
        // An hour holds at most 60 min; a fixed scale makes hours comparable day to day.
        .chartYScale(domain: 0...max(60, (hours.peak?.duration ?? 0) / 60))
        .chartXAxis {
            AxisMarks(values: [0, 6, 12, 18]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let hour = value.as(Int.self) { Text(Self.label(hour)) }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let minutes = value.as(Double.self) { Text(UsageFormat.duration(minutes * 60)) }
                }
            }
        }
    }
}
