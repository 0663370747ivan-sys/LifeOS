import SwiftUI
import SwiftData

struct MoneyListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var notificationManager: NotificationManager
    @EnvironmentObject private var storeKitManager: StoreKitManager

    @Query(sort: \MoneyItem.nextDueDate) private var moneyItems: [MoneyItem]

    @State private var activeSheet: MoneySheet?
    @State private var showPaywall = false

    var body: some View {
        List {
            if !storeKitManager.isPro {
                Section {
                    Text("Безкоштовний ліміт: \(moneyItems.count)/\(Limits.freeMoney) підписок")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if moneyItems.isEmpty {
                EmptyStateView(
                    title: "Немає витрат",
                    subtitle: "Додайте підписку або регулярну оплату.",
                    systemImage: "creditcard"
                )
                .listRowSeparator(.hidden)
            } else {
                ForEach(moneyItems) { item in
                    Button {
                        activeSheet = .edit(item)
                    } label: {
                        MoneyRowView(item: item)
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            delete(item)
                        } label: {
                            Label("Видалити", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Гроші")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if storeKitManager.isPro || moneyItems.count < Limits.freeMoney {
                        activeSheet = .add
                    } else {
                        showPaywall = true
                    }
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            NavigationStack {
                switch sheet {
                case .add:
                    MoneyEditorView(viewModel: MoneyEditorViewModel())
                case .edit(let item):
                    MoneyEditorView(viewModel: MoneyEditorViewModel(item: item))
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private func delete(_ item: MoneyItem) {
        context.delete(item)
        Task {
            await notificationManager.removeNotifications(for: item)
        }
    }
}

private enum MoneySheet: Identifiable {
    case add
    case edit(MoneyItem)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let item):
            return item.id.uuidString
        }
    }
}

private struct MoneyRowView: View {
    let item: MoneyItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.name)
                    .font(.headline)
                if !item.isActive {
                    Text("Пауза")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text("\(item.amount) \(item.currency) • \(item.billingCycleEnum.displayName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Наступна оплата: \(DateFormatterFactory.shortDate.string(from: item.nextDueDate))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
