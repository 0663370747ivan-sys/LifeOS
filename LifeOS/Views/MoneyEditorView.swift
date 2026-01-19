import SwiftUI
import SwiftData

struct MoneyEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notificationManager: NotificationManager

    @StateObject var viewModel: MoneyEditorViewModel
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Назва") {
                TextField("Наприклад, Spotify", text: $viewModel.name)
            }

            Section("Сума") {
                TextField("100", text: $viewModel.amountText)
                    .keyboardType(.decimalPad)
                TextField("Валюта", text: $viewModel.currency)
            }

            Section("Періодичність") {
                Picker("Цикл", selection: $viewModel.billingCycle) {
                    ForEach(BillingCycle.allCases) { cycle in
                        Text(cycle.displayName).tag(cycle)
                    }
                }
                if viewModel.billingCycle == .customDays {
                    TextField("Кожні N днів", text: $viewModel.customDaysText)
                        .keyboardType(.numberPad)
                }
                DatePicker("Наступна дата", selection: $viewModel.nextDueDate, displayedComponents: .date)
            }

            Section("Категорія") {
                TextField("Категорія", text: $viewModel.category)
            }

            Section("Нотатки") {
                TextField("Опційно", text: $viewModel.notes, axis: .vertical)
            }

            Section {
                Toggle("Активна", isOn: $viewModel.isActive)
            }
        }
        .navigationTitle("Витрата")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Зберегти") {
                    save()
                }
                .disabled(!viewModel.isValid)
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Скасувати") {
                    dismiss()
                }
            }
        }
        .alert("Помилка", isPresented: Binding(
            get: { errorMessage != nil },
            set: { _ in errorMessage = nil }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func save() {
        do {
            let item = try viewModel.save(context: context)
            Task {
                await notificationManager.removeNotifications(for: item)
                await notificationManager.scheduleNotifications(for: item)
            }
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
