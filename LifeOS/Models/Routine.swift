import Foundation
import SwiftData

enum ScheduleType: String, CaseIterable, Identifiable, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case customInterval = "customInterval"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .daily:
            return "Щодня"
        case .weekly:
            return "Щотижня"
        case .customInterval:
            return "Кожні N днів"
        }
    }
}

@Model
final class Routine {
    @Attribute(.unique) var id: UUID
    var title: String
    var scheduleType: String
    var customIntervalDays: Int?
    var timeHour: Int
    var timeMinute: Int
    var daysOfWeek: [Int]?
    var notes: String?
    var isEnabled: Bool

    init(
        id: UUID = UUID(),
        title: String,
        scheduleType: ScheduleType,
        customIntervalDays: Int? = nil,
        timeHour: Int,
        timeMinute: Int,
        daysOfWeek: [Int]? = nil,
        notes: String? = nil,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.scheduleType = scheduleType.rawValue
        self.customIntervalDays = customIntervalDays
        self.timeHour = timeHour
        self.timeMinute = timeMinute
        self.daysOfWeek = daysOfWeek
        self.notes = notes
        self.isEnabled = isEnabled
    }

    var scheduleTypeEnum: ScheduleType {
        ScheduleType(rawValue: scheduleType) ?? .daily
    }

    var timeOfDayComponents: DateComponents {
        DateComponents(hour: timeHour, minute: timeMinute)
    }
}
