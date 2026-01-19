import Foundation
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    func requestAuthorization() async {
        do {
            let center = UNUserNotificationCenter.current()
            let _ = try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            print("Notification authorization error: \(error)")
        }
    }

    func scheduleNotifications(for moneyItem: MoneyItem) async {
        guard moneyItem.isActive else { return }
        let center = UNUserNotificationCenter.current()
        let identifier = notificationIdentifier(for: moneyItem)

        let content = UNMutableNotificationContent()
        content.title = "Наближається оплата"
        content.body = "\(moneyItem.name): \(moneyItem.amount) \(moneyItem.currency)"
        content.sound = .default

        let fireDate = moneyItem.nextDueDate.addingDays(-2).settingTime(hour: 10, minute: 0)
        if fireDate <= Date() { return }
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        await center.add(request)
    }

    func scheduleNotifications(for routine: Routine) async {
        guard routine.isEnabled else { return }
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Рутина"
        content.body = routine.title
        content.sound = .default

        switch routine.scheduleTypeEnum {
        case .daily:
            let components = DateComponents(hour: routine.timeHour, minute: routine.timeMinute)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: notificationIdentifier(for: routine), content: content, trigger: trigger)
            await center.add(request)
        case .weekly:
            let days = routine.daysOfWeek ?? []
            for day in days {
                var components = DateComponents()
                components.weekday = day
                components.hour = routine.timeHour
                components.minute = routine.timeMinute
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                let identifier = notificationIdentifier(for: routine, suffix: "weekday-\(day)")
                let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
                await center.add(request)
            }
        case .customInterval:
            let intervalDays = max(routine.customIntervalDays ?? 1, 1)
            let nextDate = routine.nextOccurrence()
            let timeInterval = TimeInterval(intervalDays * 24 * 60 * 60)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(60, timeInterval), repeats: true)
            let request = UNNotificationRequest(identifier: notificationIdentifier(for: routine), content: content, trigger: trigger)
            await center.add(request)
            _ = nextDate
        }
    }

    func removeNotifications(for moneyItem: MoneyItem) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notificationIdentifier(for: moneyItem)])
    }

    func removeNotifications(for routine: Routine) async {
        let center = UNUserNotificationCenter.current()
        let baseId = notificationIdentifier(for: routine)
        var identifiers = [baseId]
        if let days = routine.daysOfWeek {
            identifiers.append(contentsOf: days.map { notificationIdentifier(for: routine, suffix: "weekday-\($0)") })
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    private func notificationIdentifier(for moneyItem: MoneyItem) -> String {
        "money-\(moneyItem.id.uuidString)"
    }

    private func notificationIdentifier(for routine: Routine, suffix: String? = nil) -> String {
        if let suffix {
            return "routine-\(routine.id.uuidString)-\(suffix)"
        }
        return "routine-\(routine.id.uuidString)"
    }
}
