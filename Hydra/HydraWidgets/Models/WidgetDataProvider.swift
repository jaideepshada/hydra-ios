import Foundation

struct WidgetSnapshot: Codable {
    var todayTotalML: Int
    var dailyGoalML: Int
    var currentStreak: Int
    var lastUpdated: Date
}

enum WidgetDataProvider {
    static let appGroupID = "group.com.jerry.hydra"
    static let snapshotKey = "widgetSnapshot"

    static func loadSnapshot() -> WidgetSnapshot {
        guard
            let defaults = UserDefaults(suiteName: appGroupID),
            let data = defaults.data(forKey: snapshotKey),
            let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else {
            return WidgetSnapshot(
                todayTotalML: 0,
                dailyGoalML: 2500,
                currentStreak: 0,
                lastUpdated: .now
            )
        }
        return snapshot
    }
}
