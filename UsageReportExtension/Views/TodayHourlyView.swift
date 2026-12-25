import Charts
import SwiftUI

/// Today by hour: 24 bars, past hours accent, current hour faded ("so far"), future empty.
struct TodayHourlyView: View {
    let hours: UsageHours

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                if hours.hasData {
                    Text("Today so far")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(UsageFormat.duration(hours.total))
                        .font(.largeTitle.bold())
                    if let busiest {
                        Text(busiest)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text("Today by hour")
                        .font(.headline)
                }
            }
            .accessibilityElement(children: .combine)
            if hours.hasData {
                HourChart(hours: hours)
                    .frame(minHeight: 160, maxHeight: 240)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)   // axis labels would collide beyond this
                if (hours.hours[hours.currentHour].duration ?? 0) > 0 {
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
        .padding(.vertical, 8)   // the host adds the side margins
        .background(Color(.secondarySystemGroupedBackground))   // same as Home's list rows
    }

    private var busiest: String? {
        guard let peak = hours.peak, let duration = peak.duration else { return nil }
        return "Busiest hour: \(HourChart.label(peak.hour)) (\(UsageFormat.duration(duration)))"
    }
}

struct HourChart: View {
    let hours: UsageHours

    /// "12 AM" / "6 PM" in the user's locale ("00" / "18" in 24-hour locales).
    static func label(_ hour: Int, calendar: Calendar = .autoupdatingCurrent) -> String {
        let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date()
        return date.formatted(.dateTime.hour())
    }

    /// Each bar spans its hour slot (with a gap), so the label at a tick sits under that hour's bar.
    private func bar(_ hour: UsageHours.Hour) -> some ChartContent {
        let start: Double = Double(hour.hour) + 0.12
        let end: Double = Double(hour.hour) + 0.88
        let minutes: Double = (hour.duration ?? 0) / 60
        let spoken: String = UsageFormat.duration(hour.duration ?? 0) + (hour.isCurrent ? " so far" : "")
        return RectangleMark(xStart: .value("Hour", start), xEnd: .value("Hour", end),
                             yStart: .value("Minutes", 0.0), yEnd: .value("Minutes", minutes))
            .foregroundStyle(Color.accentColor)
            .opacity(hour.isCurrent ? 0.55 : 1)
            .accessibilityLabel(Self.label(hour.hour))
            .accessibilityValue(spoken)
    }

    var body: some View {
        Chart {
            ForEach(hours.hours.filter { $0.duration != nil }, id: \.hour) { hour in
                bar(hour)
            }
        }
        .chartXScale(domain: 0...24)
        // An hour holds at most 60 min; a fixed scale makes hours comparable day to day.
        .chartYScale(domain: 0...max(60, (hours.peak?.duration ?? 0) / 60))
        .chartXAxis {
            AxisMarks(values: [0.0, 6, 12, 18]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let hour = value.as(Double.self) { Text(Self.label(Int(hour))) }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: [0.0, 30, 60]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let minutes = value.as(Double.self) { Text(UsageFormat.duration(minutes * 60)) }
                }
            }
        }
    }
}
