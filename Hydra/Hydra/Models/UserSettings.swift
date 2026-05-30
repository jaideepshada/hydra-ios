import Foundation
import SwiftData

@Model
final class UserSettings {
    var dailyGoalML: Int
    var hasCompletedOnboarding: Bool
    var studyModeEnabled: Bool
    var reminderEnabled: Bool
    var reminderIntervalMinutes: Int
    var currentStreak: Int
    var bestStreak: Int
    var lastStreakDate: Date?

    init(
        dailyGoalML: Int = 2500,
        hasCompletedOnboarding: Bool = false,
        studyModeEnabled: Bool = false,
        reminderEnabled: Bool = true,
        reminderIntervalMinutes: Int = 120,
        currentStreak: Int = 0,
        bestStreak: Int = 0,
        lastStreakDate: Date? = nil
    ) {
        self.dailyGoalML = dailyGoalML
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.studyModeEnabled = studyModeEnabled
        self.reminderEnabled = reminderEnabled
        self.reminderIntervalMinutes = reminderIntervalMinutes
        self.currentStreak = currentStreak
        self.bestStreak = bestStreak
        self.lastStreakDate = lastStreakDate
    }
}
