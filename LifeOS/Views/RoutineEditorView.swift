import SwiftUI
import SwiftData

struct RoutineEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notificationManager: NotificationManager

    @StateObject var viewModel: RoutineEditorViewModel
    @State private var errorMessage: String?

    private let weekDays = [1, 2, 3, 4, 5, 6, 7]

    var body: some View {
        Form {
            Section("Назва") {
                TextField("Наприклад, Ранкова зарядка", text: $viewModel.title)
            }

            Section("Розклад") {
                Picker("Тип", selection: $viewModel.scheduleType) {
                    ForEach(ScheduleType.allCases) { type in
                        Text(type.displayName).tag(type)
                    }
                }
                DatePicker("Час", selection: $viewModel.timeOfDay, displayedComponents: .hourAndMinute)

                if viewModel.scheduleType == .weekly {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Дні тижня")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4)) {
                            ForEach(weekDays, id: \.self) { day in
                                Button(action: { toggleDay(day) }) {
                                    Text(weekdayName(day))
                                        .frame(maxWidth: .infinity)
                                        .padding(8)
                                        .background(viewModel.daysOfWeek.contains(day) ? Color.accentColor.opacity(0.2) : Color.clear)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                }

                if viewModel.scheduleType == .customInterval {
                    TextField("Кожні N днів", text: $viewModel.customIntervalText)
                        .keyboardType(.numberPad)
                }
            }

            Section("Нотатки") {
                TextField("Опційно", text: $viewModel.notes, axis: .vertical)
            }

            Section {
                Toggle("Увімкнена", isOn: $viewModel.isEnabled)
            }
        }
        .navigationTitle("Рутина")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Зберегти") {
                    save()
                }
                .disabled(!viewModel.isValid)
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Скасувати") { dismiss() }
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

    private func toggleDay(_ day: Int) {
        if viewModel.daysOfWeek.contains(day) {
            viewModel.daysOfWeek.remove(day)
        } else {
            viewModel.daysOfWeek.insert(day)
        }
    }

    private func save() {
        do {
            let routine = try viewModel.save(context: context)
            Task {
                await notificationManager.removeNotifications(for: routine)
                await notificationManager.scheduleNotifications(for: routine)
            }
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func weekdayName(_ day: Int) -> String {
        let symbols = Calendar.current.shortWeekdaySymbols
        let index = max(1, min(day, symbols.count)) - 1
        return symbols[index]
    }
}
