import SwiftUI
import WidgetKit

struct HydraLockScreenView: View {
    let snapshot: WidgetSnapshot
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryInline:
            inlineView
        default:
            circularView
        }
    }

    private var circularView: some View {
        Gauge(value: Double(snapshot.todayTotalML), in: 0...Double(max(snapshot.dailyGoalML, 1))) {
            Image(systemName: "drop.fill")
        } currentValueLabel: {
            Text("\(Int(Double(snapshot.todayTotalML) / Double(max(snapshot.dailyGoalML, 1)) * 100))")
        }
        .gaugeStyle(.accessoryCircular)
    }

    private var inlineView: some View {
        Text("Hydra: \(snapshot.todayTotalML)/\(snapshot.dailyGoalML) ml")
    }
}
