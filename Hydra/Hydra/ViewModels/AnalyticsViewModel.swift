import Foundation
import SwiftData
import Combine

struct DailyStat: Identifiable {
    let id = UUID()
    let date: Date
    let totalML: Int
    let goalML: Int

    var progress: Double {
        guard goalML > 0 else { return 0 }
        return Double(totalML) / Double(goalML)
    }

    var goalMet: Bool { totalML >= goalML }
}

@MainActor
final class AnalyticsViewModel: ObservableObject {
    @Published var dailyStats: [DailyStat] = []
    @Published var averageML: Int = 0
    @Published var goalHitDays: Int = 0
    @Published var bestDayML: Int = 0
    @Published var errorMessage: String?

    private var hydrationService: HydrationService?
    private var cancellables = Set<AnyCancellable>()

    func configure(modelContext: ModelContext) {
        hydrationService = HydrationService(modelContext: modelContext)
        NotificationCenter.default.publisher(for: .hydrationDataChanged)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.refresh() }
            .store(in: &cancellables)
        refresh()
    }

    func refresh() {
        guard let hydrationService else { return }
        do {
            let logs = try hydrationService.dailyLogs(limit: 14)
            dailyStats = logs.map { DailyStat(date: $0.date, totalML: $0.totalML, goalML: $0.goalML) }
                .sorted { $0.date < $1.date }
            let totals = dailyStats.map(\.totalML)
            averageML = totals.isEmpty ? 0 : totals.reduce(0, +) / totals.count
            goalHitDays = dailyStats.filter(\.goalMet).count
            bestDayML = totals.max() ?? 0
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
