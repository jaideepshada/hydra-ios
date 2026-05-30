import Foundation
import SwiftData

@Model
final class DailyLog {
    var date: Date
    var totalML: Int
    var goalML: Int
    var goalMet: Bool

    init(date: Date, totalML: Int = 0, goalML: Int, goalMet: Bool = false) {
        self.date = Calendar.current.startOfDay(for: date)
        self.totalML = totalML
        self.goalML = goalML
        self.goalMet = goalMet
    }
}

extension DailyLog: Identifiable {}
