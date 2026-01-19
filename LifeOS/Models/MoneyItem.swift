import Foundation
import SwiftData

enum BillingCycle: String, CaseIterable, Identifiable, Codable {
    case weekly = "weekly"
    case monthly = "monthly"
    case yearly = "yearly"
    case customDays = "customDays"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weekly:
            return "Щотижня"
        case .monthly:
            return "Щомісяця"
        case .yearly:
            return "Щороку"
        case .customDays:
            return "Кожні N днів"
        }
    }
}

@Model
final class MoneyItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var amount: Decimal
    var currency: String
    var billingCycle: String
    var customDays: Int?
    var nextDueDate: Date
    var category: String
    var notes: String?
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        amount: Decimal,
        currency: String = "UAH",
        billingCycle: BillingCycle,
        customDays: Int? = nil,
        nextDueDate: Date,
        category: String,
        notes: String? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.currency = currency
        self.billingCycle = billingCycle.rawValue
        self.customDays = customDays
        self.nextDueDate = nextDueDate
        self.category = category
        self.notes = notes
        self.isActive = isActive
    }

    var billingCycleEnum: BillingCycle {
        BillingCycle(rawValue: billingCycle) ?? .monthly
    }

    var monthlyAmount: Decimal {
        switch billingCycleEnum {
        case .weekly:
            return amount * 4
        case .monthly:
            return amount
        case .yearly:
            return amount / 12
        case .customDays:
            let days = Decimal(customDays ?? 30)
            if days == 0 { return amount }
            return amount * (Decimal(30) / days)
        }
    }
}
