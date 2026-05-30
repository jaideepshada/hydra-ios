import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appSettings: AppSettings
    @Query private var settingsQuery: [UserSettings]
    @State private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                TabView(selection: $appSettings.selectedTab) {
                    DashboardView()
                        .tabItem { Label(AppTab.dashboard.title, systemImage: AppTab.dashboard.systemImage) }
                        .tag(AppTab.dashboard)

                    HistoryView()
                        .tabItem { Label(AppTab.history.title, systemImage: AppTab.history.systemImage) }
                        .tag(AppTab.history)

                    AnalyticsView()
                        .tabItem { Label(AppTab.analytics.title, systemImage: AppTab.analytics.systemImage) }
                        .tag(AppTab.analytics)

                    SettingsView()
                        .tabItem { Label(AppTab.settings.title, systemImage: AppTab.settings.systemImage) }
                        .tag(AppTab.settings)
                }
                .tint(.blue)
            } else {
                OnboardingView(isComplete: $hasCompletedOnboarding)
            }
        }
        .onAppear {
            ensureSettingsExist()
            hasCompletedOnboarding = settingsQuery.first?.hasCompletedOnboarding ?? false
        }
    }

    private func ensureSettingsExist() {
        if settingsQuery.isEmpty {
            modelContext.insert(UserSettings())
            try? modelContext.save()
        }
    }
}
