import Foundation
import Combine

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var selectedTab: AppTab = .dashboard
    @Published var showGoalCelebration = false
    @Published var pendingQuickAddML: Int?

    private init() {}
}

enum AppTab: Int, CaseIterable, Identifiable {
    case dashboard
    case history
    case analytics
    case settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Today"
        case .history: return "History"
        case .analytics: return "Analytics"
        case .settings: return "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .dashboard: return "drop.fill"
        case .history: return "calendar"
        case .analytics: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}
