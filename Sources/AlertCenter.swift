import Foundation
import UserNotifications

final class AlertCenter {

    static let shared = AlertCenter()
    private init() {}

    private let lastStateKey = "alert.lastState"
    private let lastDateKey = "alert.lastDate"

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// Envoie une notification seulement si l'état a changé depuis le dernier contrôle.
    func notifyIfNeeded(state: SignalState, score: Int) {
        let previous = UserDefaults.standard.string(forKey: lastStateKey)
        UserDefaults.standard.set(state.rawValue, forKey: lastStateKey)

        guard previous != state.rawValue else { return }
        guard state == .strongBuy || state == .trim || state == .buy else { return }

        let content = UNMutableNotificationContent()
        content.title = "World Timing — \(state.title)"
        content.body = "Score de repli \(score)/100. \(state.subtitle)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "signal-\(state.rawValue)-\(Int(Date().timeIntervalSince1970))",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        UNUserNotificationCenter.current().add(request)
    }
}
