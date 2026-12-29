import Foundation
import SwiftData

@Observable
final class AssignmentFormViewModel {
    static let reminderOptions = [30, 60, 24 * 60]

    var title = ""
    var notes = ""
    var course: Course?
    var dueDate: Date
    var priority: Priority = .medium
    var hasReminder = true
    var reminderMinutes = 60

    let assignment: Assignment?

    /// Bài mới mặc định có hạn 17:00 ngày mai.
    init(assignment: Assignment? = nil, now: Date = .now, calendar: Calendar = .studyMate) {
        self.assignment = assignment

        guard let assignment else {
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
            dueDate = TimeOfDay(hour: 17).date(on: tomorrow, calendar: calendar)
            return
        }

        dueDate = assignment.dueDate
        title = assignment.title
        notes = assignment.notes
        course = assignment.course
        priority = assignment.priority
        hasReminder = assignment.reminderMinutes != nil
        reminderMinutes = assignment.reminderMinutes ?? 60
    }

    var isEditing: Bool { assignment != nil }

    var canSave: Bool { !trimmedTitle.isEmpty }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func reminderTitle(minutes: Int) -> String {
        switch minutes {
        case 24 * 60: "1 ngày trước"
        case 60: "1 giờ trước"
        default: "\(minutes) phút trước"
        }
    }

    func save(into context: ModelContext) {
        guard canSave else { return }

        let target = assignment ?? Assignment(title: trimmedTitle, dueDate: dueDate)
        if assignment == nil {
            context.insert(target)
        }

        target.title = trimmedTitle
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        target.course = course
        target.dueDate = dueDate
        target.priority = priority
        target.reminderMinutes = hasReminder ? reminderMinutes : nil
        context.saveChanges()
    }
}
