import WidgetKit
import SwiftUI

struct HydraWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct HydraTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> HydraWidgetEntry {
        HydraWidgetEntry(
            date: .now,
            snapshot: WidgetSnapshot(todayTotalML: 1200, dailyGoalML: 2500, currentStreak: 3, lastUpdated: .now)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (HydraWidgetEntry) -> Void) {
        completion(HydraWidgetEntry(date: .now, snapshot: WidgetDataProvider.loadSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HydraWidgetEntry>) -> Void) {
        let entry = HydraWidgetEntry(date: .now, snapshot: WidgetDataProvider.loadSnapshot())
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct HydraHomeWidget: Widget {
    let kind = "HydraHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HydraTimelineProvider()) { entry in
            HydraHomeWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Hydra")
        .description("Track today's hydration at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct HydraLockScreenWidget: Widget {
    let kind = "HydraLockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HydraTimelineProvider()) { entry in
            HydraLockScreenView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Hydra Lock")
        .description("Hydration progress on your lock screen.")
        .supportedFamilies([.accessoryCircular, .accessoryInline])
    }
}

@main
struct HydraWidgetsBundle: WidgetBundle {
    var body: some Widget {
        HydraHomeWidget()
        HydraLockScreenWidget()
    }
}
