import SwiftUI
import SwiftData

struct RoutineListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var notificationManager: NotificationManager
    @EnvironmentObject private var storeKitManager: StoreKitManager

    @Query private var routines: [Routine]

    @State private var activeSheet: RoutineSheet?
    @State private var showPaywall = false

    var body: some View {
        List {
            if !storeKitManager.isPro {
                Section {
                    Text("Безкоштовний ліміт: \(routines.count)/\(Limits.freeRoutines) рутин")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if routines.isEmpty {
                EmptyStateView(
                    title: "Немає рутин",
                    subtitle: "Додайте звичку чи нагадування.",
                    systemImage: "clock"
                )
                .listRowSeparator(.hidden)
            } else {
                ForEach(routines) { routine in
                    Button {
                        activeSheet = .edit(routine)
                    } label: {
                        RoutineRowView(routine: routine)
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            delete(routine)
                        } label: {
                            Label("Видалити", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Час")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if storeKitManager.isPro || routines.count < Limits.freeRoutines {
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
                    RoutineEditorView(viewModel: RoutineEditorViewModel())
                case .edit(let routine):
                    RoutineEditorView(viewModel: RoutineEditorViewModel(routine: routine))
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private func delete(_ routine: Routine) {
        context.delete(routine)
        Task {
            await notificationManager.removeNotifications(for: routine)
        }
    }
}

private enum RoutineSheet: Identifiable {
    case add
    case edit(Routine)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let routine):
            return routine.id.uuidString
        }
    }
}

private struct RoutineRowView: View {
    let routine: Routine

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(routine.title)
                    .font(.headline)
                if !routine.isEnabled {
                    Text("Вимкнено")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text(scheduleDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Наступна: \(DateFormatterFactory.shortDate.string(from: routine.nextOccurrence()))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var scheduleDescription: String {
        switch routine.scheduleTypeEnum {
        case .daily:
            return "Щодня о \(DateFormatterFactory.timeOnly.string(from: routine.nextOccurrence()))"
        case .weekly:
            let days = (routine.daysOfWeek ?? []).map { weekdayName($0) }.joined(separator: ", ")
            return "Щотижня: \(days)"
        case .customInterval:
            let interval = routine.customIntervalDays ?? 1
            return "Кожні \(interval) дн."
        }
    }

    private func weekdayName(_ day: Int) -> String {
        let symbols = Calendar.current.shortWeekdaySymbols
        let index = max(1, min(day, symbols.count)) - 1
        return symbols[index]
    }
}
