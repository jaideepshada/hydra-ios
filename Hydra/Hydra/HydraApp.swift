// HydraApp.swift
// Hydra – Hydration Tracker
// Entry point for the app

import SwiftUI
import SwiftData
import UserNotifications

@main
struct HydraApp: App {
    
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var appSettings = AppSettings.shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WaterEntry.self,
            DailyLog.self,
            UserSettings.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notificationManager)
                .environmentObject(appSettings)
                .onOpenURL { url in
                    handleWidgetURL(url)
                }
        }
        .modelContainer(sharedModelContainer)
    }
    
    /// Handle deep links from widgets (e.g., quick-add water)
    private func handleWidgetURL(_ url: URL) {
        guard url.scheme == "hydra" else { return }
        let host = url.host ?? ""
        if host == "add250" {
            NotificationCenter.default.post(name: .quickAddWater, object: 250)
        } else if host == "add500" {
            NotificationCenter.default.post(name: .quickAddWater, object: 500)
        }
    }
}