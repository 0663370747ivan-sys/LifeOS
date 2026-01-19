import Foundation

extension Routine {
    func nextOccurrence(from date: Date = Date()) -> Date {
        let calendar = Calendar.current
        let base = date.settingTime(hour: timeHour, minute: timeMinute)

        switch scheduleTypeEnum {
        case .daily:
            if base >= date { return base }
            return calendar.date(byAdding: .day, value: 1, to: base) ?? base
        case .weekly:
            let days = daysOfWeek ?? []
            guard !days.isEmpty else {
                if base >= date { return base }
                return calendar.date(byAdding: .day, value: 7, to: base) ?? base
            }
            for offset in 0..<7 {
                if let candidate = calendar.date(byAdding: .day, value: offset, to: base) {
                    let weekday = calendar.component(.weekday, from: candidate)
                    if days.contains(weekday) && candidate >= date {
                        return candidate
                    }
                }
            }
            return base
        case .customInterval:
            let intervalDays = max(customIntervalDays ?? 1, 1)
            if base >= date { return base }
            return calendar.date(byAdding: .day, value: intervalDays, to: base) ?? base
        }
    }
}
