import Foundation
import UserNotifications
import Combine

final class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        refreshAuthorizationStatus()
    }

    func refreshAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.authorizationStatus = settings.authorizationStatus
            }
        }
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run { refreshAuthorizationStatus() }
            return granted
        } catch {
            return false
        }
    }

    func scheduleReminders(intervalMinutes: Int, studyMode: Bool) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        if studyMode {
            scheduleStudyModeReminders()
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Time to hydrate 💧"
        content.body = "Stay on track — log a glass of water."
        content.sound = .default
        content.categoryIdentifier = "HYDRATION_REMINDER"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(intervalMinutes * 60), repeats: true)
        let request = UNNotificationRequest(identifier: "hydration.reminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func scheduleStudyModeReminders() {
        let content = UNMutableNotificationContent()
        content.title = "Study break 💧"
        content.body = "Drink 500 ml and stretch for 2 minutes."
        content.sound = .default
        content.categoryIdentifier = "STUDY_MODE"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 90 * 60, repeats: true)
        let request = UNNotificationRequest(identifier: "study.mode", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func registerCategories() {
        let log250 = UNNotificationAction(identifier: "LOG_250", title: "Log 250 ml 💧")
        let log500 = UNNotificationAction(identifier: "LOG_500", title: "Log 500 ml 💧")
        let reminderCategory = UNNotificationCategory(
            identifier: "HYDRATION_REMINDER",
            actions: [log250, log500],
            intentIdentifiers: []
        )
        let studyCategory = UNNotificationCategory(
            identifier: "STUDY_MODE",
            actions: [log500],
            intentIdentifiers: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([reminderCategory, studyCategory])
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        switch response.actionIdentifier {
        case "LOG_250":
            NotificationCenter.default.post(name: .quickAddWater, object: 250)
        case "LOG_500":
            NotificationCenter.default.post(name: .quickAddWater, object: 500)
        default:
            break
        }
        completionHandler()
    }
}
