import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var notificationManager: NotificationManager
    @EnvironmentObject private var storeKitManager: StoreKitManager
    @AppStorage("lastOpenDate") private var lastOpenTimestamp: Double = Date().timeIntervalSince1970

    @Query(sort: \MoneyItem.nextDueDate) private var moneyItems: [MoneyItem]
    @Query private var routines: [Routine]

    @State private var showActionSheet = false
    @State private var activeSheet: DashboardSheet?
    @State private var showPaywall = false

    private let insightEngine = InsightEngine()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                summaryCards

                insightsSection
            }
            .padding()
        }
        .navigationTitle("Dashboard")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showActionSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
            }
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
        .confirmationDialog("Додати", isPresented: $showActionSheet) {
            Button("Підписку/витрату") {
                if storeKitManager.isPro || moneyItems.count < Limits.freeMoney {
                    activeSheet = .money
                } else {
                    showPaywall = true
                }
            }
            Button("Рутину") {
                if storeKitManager.isPro || routines.count < Limits.freeRoutines {
                    activeSheet = .routine
                } else {
                    showPaywall = true
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .money:
                NavigationStack {
                    MoneyEditorView(viewModel: MoneyEditorViewModel())
                }
            case .routine:
                NavigationStack {
                    RoutineEditorView(viewModel: RoutineEditorViewModel())
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private var summaryCards: some View {
        VStack(spacing: 12) {
            SummaryCardView(
                title: "Місячні витрати",
                value: monthlyTotalText,
                systemImage: "banknote"
            )

            SummaryCardView(
                title: "Найближча оплата",
                value: upcomingPaymentText,
                systemImage: "calendar"
            )

            SummaryCardView(
                title: "Наступна рутина",
                value: nextRoutineText,
                systemImage: "checkmark.circle"
            )
        }
    }

    private var insightsSection: some View {
        let insights = insightEngine.generateInsights(
            moneyItems: moneyItems,
            routines: routines,
            lastOpenDate: Date(timeIntervalSince1970: lastOpenTimestamp)
        )
        let visibleInsights = storeKitManager.isPro ? insights : Array(insights.prefix(Limits.freeInsights))

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Інсайти")
                    .font(.headline)
                Spacer()
                NavigationLink("Дивитися всі") {
                    InsightsListView()
                }
                .font(.subheadline)
            }

            if visibleInsights.isEmpty {
                EmptyStateView(
                    title: "Поки що немає інсайтів",
                    subtitle: "Додайте витрати та рутини, щоб отримати поради.",
                    systemImage: "sparkles"
                )
            } else {
                ForEach(visibleInsights) { insight in
                    InsightRowView(insight: insight)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var monthlyTotalText: String {
        let total = moneyItems.filter { $0.isActive }.reduce(Decimal(0)) { $0 + $1.monthlyAmount }
        return "\(total) UAH"
    }

    private var upcomingPaymentText: String {
        guard let next = moneyItems.filter({ $0.isActive }).min(by: { $0.nextDueDate < $1.nextDueDate }) else {
            return "Немає оплат"
        }
        let dateText = DateFormatterFactory.shortDate.string(from: next.nextDueDate)
        return "\(next.name) — \(dateText)"
    }

    private var nextRoutineText: String {
        guard let next = routines.filter({ $0.isEnabled }).min(by: { $0.nextOccurrence() < $1.nextOccurrence() }) else {
            return "Немає рутин"
        }
        let dateText = DateFormatterFactory.shortDate.string(from: next.nextOccurrence())
        let timeText = DateFormatterFactory.timeOnly.string(from: next.nextOccurrence())
        return "\(next.title) — \(dateText) \(timeText)"
    }
}

private enum DashboardSheet: Identifiable {
    case money
    case routine

    var id: String {
        switch self {
        case .money: return "money"
        case .routine: return "routine"
        }
    }
}
