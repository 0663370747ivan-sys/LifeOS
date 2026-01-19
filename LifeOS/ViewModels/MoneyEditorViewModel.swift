import Foundation
import SwiftData

@MainActor
final class MoneyEditorViewModel: ObservableObject {
    @Published var name: String
    @Published var amountText: String
    @Published var currency: String
    @Published var billingCycle: BillingCycle
    @Published var customDaysText: String
    @Published var nextDueDate: Date
    @Published var category: String
    @Published var notes: String
    @Published var isActive: Bool

    private var moneyItem: MoneyItem?

    init(item: MoneyItem? = nil) {
        self.moneyItem = item
        self.name = item?.name ?? ""
        self.amountText = item.map { "\($0.amount)" } ?? ""
        self.currency = item?.currency ?? "UAH"
        self.billingCycle = item?.billingCycleEnum ?? .monthly
        self.customDaysText = item?.customDays.map { "\($0)" } ?? ""
        self.nextDueDate = item?.nextDueDate ?? Date()
        self.category = item?.category ?? ""
        self.notes = item?.notes ?? ""
        self.isActive = item?.isActive ?? true
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && amountDecimal > 0
    }

    var amountDecimal: Decimal {
        Decimal(string: amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    var customDays: Int? {
        Int(customDaysText)
    }

    func save(context: ModelContext) throws -> MoneyItem {
        guard isValid else {
            throw ValidationError.invalidForm
        }

        if let moneyItem {
            moneyItem.name = name
            moneyItem.amount = amountDecimal
            moneyItem.currency = currency
            moneyItem.billingCycle = billingCycle.rawValue
            moneyItem.customDays = customDays
            moneyItem.nextDueDate = nextDueDate
            moneyItem.category = category
            moneyItem.notes = notes.isEmpty ? nil : notes
            moneyItem.isActive = isActive
            return moneyItem
        }

        let newItem = MoneyItem(
            name: name,
            amount: amountDecimal,
            currency: currency,
            billingCycle: billingCycle,
            customDays: customDays,
            nextDueDate: nextDueDate,
            category: category,
            notes: notes.isEmpty ? nil : notes,
            isActive: isActive
        )
        context.insert(newItem)
        return newItem
    }

    enum ValidationError: LocalizedError {
        case invalidForm

        var errorDescription: String? {
            "Заповніть назву та суму більше 0."
        }
    }
}
