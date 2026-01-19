import SwiftUI
import SwiftData

struct InsightsListView: View {
    @EnvironmentObject private var storeKitManager: StoreKitManager
    @AppStorage("lastOpenDate") private var lastOpenTimestamp: Double = Date().timeIntervalSince1970

    @Query private var moneyItems: [MoneyItem]
    @Query private var routines: [Routine]

    @State private var showPaywall = false

    private let insightEngine = InsightEngine()

    var body: some View {
        let insights = insightEngine.generateInsights(
            moneyItems: moneyItems,
            routines: routines,
            lastOpenDate: Date(timeIntervalSince1970: lastOpenTimestamp)
        )
        let visibleInsights = storeKitManager.isPro ? insights : Array(insights.prefix(Limits.freeInsights))

        List {
            if insights.isEmpty {
                EmptyStateView(
                    title: "Інсайти ще не готові",
                    subtitle: "Додайте дані, щоб отримати поради.",
                    systemImage: "sparkles"
                )
                .listRowSeparator(.hidden)
            } else {
                ForEach(visibleInsights) { insight in
                    InsightRowView(insight: insight)
                }
            }

            if !storeKitManager.isPro && insights.count > Limits.freeInsights {
                Section {
                    Button("Розблокувати всі інсайти") {
                        showPaywall = true
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Інсайти")
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}
