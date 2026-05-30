import Foundation
import SwiftData
import Combine

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var todayTotalML: Int = 0
    @Published var dailyGoalML: Int = 2500
    @Published var currentStreak: Int = 0
    @Published var studyModeEnabled: Bool = false
    @Published var todayEntries: [WaterEntry] = []
    @Published var errorMessage: String?

    private var hydrationService: HydrationService?
    private var cancellables = Set<AnyCancellable>()

    func configure(modelContext: ModelContext) {
        hydrationService = HydrationService(modelContext: modelContext)
        NotificationCenter.default.publisher(for: .hydrationDataChanged)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.refresh() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: .quickAddWater)
            .compactMap { $0.object as? Int }
            .receive(on: RunLoop.main)
            .sink { [weak self] amount in self?.quickAdd(amountML: amount, source: .notification) }
            .store(in: &cancellables)
        refresh()
    }

    var progress: Double {
        guard dailyGoalML > 0 else { return 0 }
        return Double(todayTotalML) / Double(dailyGoalML)
    }

    var remainingML: Int {
        max(dailyGoalML - todayTotalML, 0)
    }

    func refresh() {
        guard let hydrationService else { return }
        do {
            let settings = try hydrationService.fetchSettings()
            dailyGoalML = settings.dailyGoalML
            currentStreak = settings.currentStreak
            studyModeEnabled = settings.studyModeEnabled
            todayTotalML = try hydrationService.todayTotalML()
            todayEntries = try hydrationService.entries(for: .now)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func quickAdd(amountML: Int, source: WaterSource = .quickAdd) {
        guard let hydrationService else { return }
        do {
            try hydrationService.addWater(amountML: amountML, source: source)
            HapticService.success()
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteEntry(_ entry: WaterEntry) {
        guard let hydrationService else { return }
        do {
            try hydrationService.deleteEntry(entry)
            HapticService.lightImpact()
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleStudyMode() {
        guard let hydrationService else { return }
        do {
            let newValue = !studyModeEnabled
            try hydrationService.setStudyMode(newValue)
            let settings = try hydrationService.fetchSettings()
            NotificationManager.shared.scheduleReminders(
                intervalMinutes: settings.reminderIntervalMinutes,
                studyMode: newValue
            )
            studyModeEnabled = newValue
            HapticService.selection()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
