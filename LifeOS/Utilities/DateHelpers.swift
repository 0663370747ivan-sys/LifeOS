import Foundation

extension Decimal {
    static func * (lhs: Decimal, rhs: Decimal) -> Decimal {
        var left = lhs
        var right = rhs
        var result = Decimal()
        NSDecimalMultiply(&result, &left, &right, .plain)
        return result
    }

    static func / (lhs: Decimal, rhs: Decimal) -> Decimal {
        var left = lhs
        var right = rhs
        var result = Decimal()
        NSDecimalDivide(&result, &left, &right, .plain)
        return result
    }

    static func * (lhs: Decimal, rhs: Int) -> Decimal {
        lhs * Decimal(rhs)
    }
}

extension Date {
    func addingDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    func settingTime(hour: Int, minute: Int) -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: self)
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? self
    }
}

struct DateFormatterFactory {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    static let timeOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
}
