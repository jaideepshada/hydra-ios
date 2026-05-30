import Foundation

struct WidgetSnapshot: Codable {
    var todayTotalML: Int
    var dailyGoalML: Int
    var currentStreak: Int
    var lastUpdated: Date
}

enum WidgetSyncService {
    static let appGroupID = "group.com.jerry.hydra"
    static let snapshotKey = "widgetSnapshot"

    static func saveSnapshot(_ snapshot: WidgetSnapshot) {
        guard let defaults = UserDefaults(suiteName: appGroupID) else { return }
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: snapshotKey)
        }
        WidgetRefreshService.reloadAllWidgets()
    }

    static func loadSnapshot() -> WidgetSnapshot? {
        guard
            let defaults = UserDefaults(suiteName: appGroupID),
            let data = defaults.data(forKey: snapshotKey),
            let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else {
            return nil
        }
        return snapshot
    }
}
