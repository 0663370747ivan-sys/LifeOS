import Foundation
import SwiftData

@MainActor
final class RoutineEditorViewModel: ObservableObject {
    @Published var title: String
    @Published var scheduleType: ScheduleType
    @Published var customIntervalText: String
    @Published var timeOfDay: Date
    @Published var daysOfWeek: Set<Int>
    @Published var notes: String
    @Published var isEnabled: Bool

    private var routine: Routine?

    init(routine: Routine? = nil) {
        self.routine = routine
        self.title = routine?.title ?? ""
        self.scheduleType = routine?.scheduleTypeEnum ?? .daily
        self.customIntervalText = routine?.customIntervalDays.map { "\($0)" } ?? ""
        let now = Date()
        let time = Calendar.current.date(from: routine?.timeOfDayComponents ?? DateComponents(hour: 9, minute: 0)) ?? now
        self.timeOfDay = time
        self.daysOfWeek = Set(routine?.daysOfWeek ?? [])
        self.notes = routine?.notes ?? ""
        self.isEnabled = routine?.isEnabled ?? true
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var customIntervalDays: Int? {
        Int(customIntervalText)
    }

    func save(context: ModelContext) throws -> Routine {
        guard isValid else {
            throw ValidationError.invalidForm
        }

        let hour = Calendar.current.component(.hour, from: timeOfDay)
        let minute = Calendar.current.component(.minute, from: timeOfDay)

        if let routine {
            routine.title = title
            routine.scheduleType = scheduleType.rawValue
            routine.customIntervalDays = customIntervalDays
            routine.timeHour = hour
            routine.timeMinute = minute
            routine.daysOfWeek = daysOfWeek.isEmpty ? nil : Array(daysOfWeek).sorted()
            routine.notes = notes.isEmpty ? nil : notes
            routine.isEnabled = isEnabled
            return routine
        }

        let newRoutine = Routine(
            title: title,
            scheduleType: scheduleType,
            customIntervalDays: customIntervalDays,
            timeHour: hour,
            timeMinute: minute,
            daysOfWeek: daysOfWeek.isEmpty ? nil : Array(daysOfWeek).sorted(),
            notes: notes.isEmpty ? nil : notes,
            isEnabled: isEnabled
        )
        context.insert(newRoutine)
        return newRoutine
    }

    enum ValidationError: LocalizedError {
        case invalidForm

        var errorDescription: String? {
            "Заповніть назву рутини."
        }
    }
}
