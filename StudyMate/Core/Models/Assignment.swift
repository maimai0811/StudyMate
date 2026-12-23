import Foundation
import SwiftData

@Model
final class Assignment {
    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""
    var dueDate: Date = Date()
    var priorityRaw: Int = 1
    var isCompleted: Bool = false
    var completedAt: Date?
    /// Số phút nhắc trước hạn nộp; `nil` nghĩa là không nhắc.
    var reminderMinutes: Int?
    var createdAt: Date = Date()
    var course: Course?

    init(
        title: String,
        notes: String = "",
        dueDate: Date,
        priority: Priority = .medium,
        reminderMinutes: Int? = nil,
        course: Course? = nil
    ) {
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.priorityRaw = priority.rawValue
        self.reminderMinutes = reminderMinutes
        self.course = course
    }

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    func isOverdue(now: Date = .now) -> Bool {
        !isCompleted && dueDate < now
    }

    func setCompleted(_ completed: Bool, at date: Date = .now) {
        isCompleted = completed
        completedAt = completed ? date : nil
    }
}
