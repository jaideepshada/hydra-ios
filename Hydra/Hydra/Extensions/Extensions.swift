import Foundation
import SwiftUI

extension Notification.Name {
    static let quickAddWater = Notification.Name("quickAddWater")
    static let studyModeChanged = Notification.Name("studyModeChanged")
    static let hydrationDataChanged = Notification.Name("hydrationDataChanged")
}

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }

    var dayKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}

extension Int {
    var formattedML: String {
        "\(self) ml"
    }
}

extension Double {
    var hydrationProgress: Double {
        min(max(self, 0), 1)
    }
}

extension Color {
    static let hydraBackground = Color(.systemGroupedBackground)
}
