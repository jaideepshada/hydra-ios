import UIKit
import WidgetKit

enum HapticService {
    static func lightImpact() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func mediumImpact() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

enum WidgetRefreshService {
    static func reloadAllWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
