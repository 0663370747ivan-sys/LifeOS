import Foundation

struct InsightEngine {
    func generateInsights(moneyItems: [MoneyItem], routines: [Routine], lastOpenDate: Date) -> [Insight] {
        var insights: [Insight] = []
        let now = Date()

        let activeMoney = moneyItems.filter { $0.isActive }
        let activeRoutines = routines.filter { $0.isEnabled }

        if let upcoming = activeMoney.min(by: { $0.nextDueDate < $1.nextDueDate }),
           Calendar.current.dateComponents([.day], from: now, to: upcoming.nextDueDate).day ?? 99 <= 3 {
            insights.append(
                Insight(
                    title: "Наближається оплата",
                    message: "Скоро оплата за \(upcoming.name). Перевірте баланс.",
                    severity: .warn,
                    createdAt: now,
                    action: .openMoney
                )
            )
        }

        let monthlySpend = activeMoney.reduce(Decimal(0)) { $0 + $1.monthlyAmount }
        if monthlySpend > Decimal(2000) {
            insights.append(
                Insight(
                    title: "Високі щомісячні витрати",
                    message: "Ваші підписки перевищують 2000 UAH на місяць.",
                    severity: .warn,
                    createdAt: now,
                    action: .openMoney
                )
            )
        }

        if activeMoney.count >= 5 {
            insights.append(
                Insight(
                    title: "Багато підписок",
                    message: "У вас вже \(activeMoney.count) активних витрат.",
                    severity: .info,
                    createdAt: now,
                    action: .openMoney
                )
            )
        }

        if activeRoutines.count >= 6 {
            insights.append(
                Insight(
                    title: "Забагато рутин",
                    message: "Спробуйте спростити розклад.",
                    severity: .info,
                    createdAt: now,
                    action: .openTime
                )
            )
        }

        let daysSinceOpen = Calendar.current.dateComponents([.day], from: lastOpenDate, to: now).day ?? 0
        if daysSinceOpen >= 7 {
            insights.append(
                Insight(
                    title: "Поверніться до LifeOS",
                    message: "Минуло \(daysSinceOpen) днів без відкриття додатку.",
                    severity: .info,
                    createdAt: now,
                    action: nil
                )
            )
        }

        return insights
    }
}
