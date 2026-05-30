import Foundation
import SwiftData

@MainActor
final class HydrationService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchSettings() throws -> UserSettings {
        let descriptor = FetchDescriptor<UserSettings>()
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        let settings = UserSettings()
        modelContext.insert(settings)
        try modelContext.save()
        return settings
    }

    func todayTotalML() throws -> Int {
        try entries(for: .now).reduce(0) { $0 + $1.amountML }
    }

    func entries(for date: Date) throws -> [WaterEntry] {
        let start = date.startOfDay
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? start
        let descriptor = FetchDescriptor<WaterEntry>(
            predicate: #Predicate { entry in
                entry.timestamp >= start && entry.timestamp < end
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func dailyLogs(limit: Int = 30) throws -> [DailyLog] {
        var descriptor = FetchDescriptor<DailyLog>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }

    @discardableResult
    func addWater(amountML: Int, source: WaterSource = .manual) throws -> WaterEntry {
        let settings = try fetchSettings()
        let entry = WaterEntry(amountML: amountML, source: source)
        modelContext.insert(entry)

        let todayTotal = try entries(for: .now).reduce(0) { $0 + $1.amountML }
        try upsertDailyLog(for: .now, totalML: todayTotal, goalML: settings.dailyGoalML)

        if todayTotal >= settings.dailyGoalML && todayTotal - amountML < settings.dailyGoalML {
            try updateStreak(settings: settings, goalMetToday: true)
            AppSettings.shared.showGoalCelebration = true
        }

        try modelContext.save()
        syncWidget(settings: settings, todayTotal: todayTotal)
        NotificationCenter.default.post(name: .hydrationDataChanged, object: nil)
        return entry
    }

    func deleteEntry(_ entry: WaterEntry) throws {
        modelContext.delete(entry)
        let settings = try fetchSettings()
        let todayTotal = try todayTotalML()
        try upsertDailyLog(for: .now, totalML: todayTotal, goalML: settings.dailyGoalML)
        try modelContext.save()
        syncWidget(settings: settings, todayTotal: todayTotal)
        NotificationCenter.default.post(name: .hydrationDataChanged, object: nil)
    }

    func updateDailyGoal(_ goalML: Int) throws {
        let settings = try fetchSettings()
        settings.dailyGoalML = goalML
        let todayTotal = try todayTotalML()
        try upsertDailyLog(for: .now, totalML: todayTotal, goalML: goalML)
        try modelContext.save()
        syncWidget(settings: settings, todayTotal: todayTotal)
    }

    func completeOnboarding(goalML: Int) throws {
        let settings = try fetchSettings()
        settings.dailyGoalML = goalML
        settings.hasCompletedOnboarding = true
        try modelContext.save()
    }

    func setStudyMode(_ enabled: Bool) throws {
        let settings = try fetchSettings()
        settings.studyModeEnabled = enabled
        try modelContext.save()
        NotificationCenter.default.post(name: .studyModeChanged, object: enabled)
    }

    func setRemindersEnabled(_ enabled: Bool) throws {
        let settings = try fetchSettings()
        settings.reminderEnabled = enabled
        try modelContext.save()
    }

    private func upsertDailyLog(for date: Date, totalML: Int, goalML: Int) throws {
        let day = date.startOfDay
        let descriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { log in
                log.date == day
            }
        )
        if let log = try modelContext.fetch(descriptor).first {
            log.totalML = totalML
            log.goalML = goalML
            log.goalMet = totalML >= goalML
        } else {
            modelContext.insert(
                DailyLog(date: day, totalML: totalML, goalML: goalML, goalMet: totalML >= goalML)
            )
        }
    }

    private func updateStreak(settings: UserSettings, goalMetToday: Bool) throws {
        guard goalMetToday else { return }
        let today = Date.now.startOfDay
        if let last = settings.lastStreakDate?.startOfDay {
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
            if last == today {
                return
            } else if last == yesterday {
                settings.currentStreak += 1
            } else {
                settings.currentStreak = 1
            }
        } else {
            settings.currentStreak = 1
        }
        settings.lastStreakDate = today
        settings.bestStreak = max(settings.bestStreak, settings.currentStreak)
    }

    private func syncWidget(settings: UserSettings, todayTotal: Int) {
        WidgetSyncService.saveSnapshot(
            WidgetSnapshot(
                todayTotalML: todayTotal,
                dailyGoalML: settings.dailyGoalML,
                currentStreak: settings.currentStreak,
                lastUpdated: .now
            )
        )
    }
}
