import Foundation
import UserNotifications

enum NotificationHelper {

    static func requestAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return }

            UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .sound]
            ) { _, error in
                if let error {
                    print("Error solicitando permiso de notificaciones:", error)
                }
            }
        }
    }

    static func notifySevereWeather(cityName: String, condition: String) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else { return }

            let content = UNMutableNotificationContent()
            content.title = "Alerta de clima en \(cityName)"
            content.body = "Condición actual: \(condition). Revisa el pronóstico antes de salir."
            content.sound = .default

            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            )

            UNUserNotificationCenter.current().add(request)
        }
    }
}
