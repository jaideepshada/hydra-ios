import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var notificationManager: NotificationManager
    @State private var settings: UserSettings?
    @State private var showGoalEditor = false
    @State private var editedGoal = 2500

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily Goal") {
                    HStack {
                        Text("Target")
                        Spacer()
                        Text("\(settings?.dailyGoalML ?? 2500) ml")
                            .foregroundStyle(.secondary)
                    }
                    Button("Edit Goal") {
                        editedGoal = settings?.dailyGoalML ?? 2500
                        showGoalEditor = true
                    }
                }

                Section("Reminders") {
                    Toggle("Enable Reminders", isOn: remindersBinding)
                    if settings?.reminderEnabled == true {
                        Stepper(
                            "Every \(settings?.reminderIntervalMinutes ?? 120) min",
                            value: intervalBinding,
                            in: 60...240,
                            step: 30
                        )
                    }
                    Text("Notification status: \(authorizationLabel)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Request Permission") {
                        Task { _ = await notificationManager.requestAuthorization() }
                    }
                }

                Section("Study Mode") {
                    Toggle("Study Mode", isOn: studyModeBinding)
                    Text("Sends reminders every ~90 minutes to drink 500 ml and stretch.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Streaks") {
                    HStack {
                        Text("Current Streak")
                        Spacer()
                        Text("\(settings?.currentStreak ?? 0) days")
                    }
                    HStack {
                        Text("Best Streak")
                        Spacer()
                        Text("\(settings?.bestStreak ?? 0) days")
                    }
                }
            }
            .navigationTitle("Settings")
            .onAppear(perform: loadSettings)
            .sheet(isPresented: $showGoalEditor) {
                GoalEditorSheet(goalML: $editedGoal) {
                    saveGoal()
                    showGoalEditor = false
                }
            }
        }
    }

    private var authorizationLabel: String {
        switch notificationManager.authorizationStatus {
        case .authorized: return "Authorized"
        case .denied: return "Denied"
        case .notDetermined: return "Not determined"
        default: return "Unknown"
        }
    }

    private var remindersBinding: Binding<Bool> {
        Binding(
            get: { settings?.reminderEnabled ?? true },
            set: { newValue in
                settings?.reminderEnabled = newValue
                persistReminders()
            }
        )
    }

    private var intervalBinding: Binding<Int> {
        Binding(
            get: { settings?.reminderIntervalMinutes ?? 120 },
            set: { newValue in
                settings?.reminderIntervalMinutes = newValue
                persistReminders()
            }
        )
    }

    private var studyModeBinding: Binding<Bool> {
        Binding(
            get: { settings?.studyModeEnabled ?? false },
            set: { newValue in
                guard let service = hydrationService else { return }
                try? service.setStudyMode(newValue)
                settings?.studyModeEnabled = newValue
                persistReminders()
            }
        )
    }

    private var hydrationService: HydrationService? {
        HydrationService(modelContext: modelContext)
    }

    private func loadSettings() {
        settings = try? hydrationService?.fetchSettings()
        notificationManager.registerCategories()
    }

    private func saveGoal() {
        try? hydrationService?.updateDailyGoal(editedGoal)
        settings?.dailyGoalML = editedGoal
    }

    private func persistReminders() {
        guard let settings else { return }
        try? hydrationService?.setRemindersEnabled(settings.reminderEnabled)
        if settings.reminderEnabled {
            notificationManager.scheduleReminders(
                intervalMinutes: settings.reminderIntervalMinutes,
                studyMode: settings.studyModeEnabled
            )
        } else {
            notificationManager.scheduleReminders(intervalMinutes: settings.reminderIntervalMinutes, studyMode: false)
        }
    }
}

struct GoalEditorSheet: View {
    @Binding var goalML: Int
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Stepper("Daily goal: \(goalML) ml", value: $goalML, in: 1000...5000, step: 100)
            }
            .navigationTitle("Daily Goal")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(); dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
