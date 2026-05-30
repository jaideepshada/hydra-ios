import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var notificationManager: NotificationManager
    @Binding var isComplete: Bool

    @State private var page = 0
    @State private var dailyGoal = 2500

    var body: some View {
        TabView(selection: $page) {
            onboardingPage(
                title: "Welcome to Hydra",
                message: "Track your daily water intake and build a healthy hydration habit.",
                systemImage: "drop.fill"
            ).tag(0)

            onboardingPage(
                title: "Set Your Goal",
                message: "Choose a daily target that fits your lifestyle.",
                systemImage: "target"
            )
            .overlay(alignment: .bottom) {
                Stepper("Daily goal: \(dailyGoal) ml", value: $dailyGoal, in: 1000...5000, step: 100)
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding()
            }
            .tag(1)

            onboardingPage(
                title: "Stay Reminded",
                message: "Hydra can nudge you throughout the day so you never forget to drink.",
                systemImage: "bell.badge.fill"
            ).tag(2)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .safeAreaInset(edge: .bottom) {
            Button(page == 2 ? "Get Started" : "Continue") {
                if page < 2 {
                    page += 1
                } else {
                    finishOnboarding()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .padding()
        }
    }

    private func onboardingPage(title: String, message: String, systemImage: String) -> some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: systemImage)
                .font(.system(size: 64))
                .foregroundStyle(.blue)
            Text(title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
            Spacer()
        }
    }

    private func finishOnboarding() {
        let service = HydrationService(modelContext: modelContext)
        try? service.completeOnboarding(goalML: dailyGoal)
        notificationManager.registerCategories()
        Task {
            let granted = await notificationManager.requestAuthorization()
            if granted, let settings = try? service.fetchSettings() {
                notificationManager.scheduleReminders(
                    intervalMinutes: settings.reminderIntervalMinutes,
                    studyMode: settings.studyModeEnabled
                )
            }
            await MainActor.run { isComplete = true }
        }
    }
}
