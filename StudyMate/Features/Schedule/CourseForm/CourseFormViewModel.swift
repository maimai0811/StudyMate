import Foundation
import SwiftData

@Observable
final class CourseFormViewModel {
    static let reminderOptions = [5, 10, 15, 30]

    var name = ""
    var code = ""
    var teacher = ""
    var room = ""
    var colorHex = CourseColor.indigo.hex
    var meetings: [MeetingDraft] = [MeetingDraft()]
    var remindBeforeClass = true
    var reminderMinutes = 15

    let course: Course?

    init(course: Course? = nil) {
        self.course = course
        guard let course else { return }
        name = course.name
        code = course.code
        teacher = course.teacher
        room = course.room
        colorHex = course.colorHex
        meetings = course.sortedMeetings.map { MeetingDraft(meeting: $0) }
        if meetings.isEmpty { meetings = [MeetingDraft()] }
        remindBeforeClass = course.remindBeforeClass
        reminderMinutes = course.reminderMinutes
    }

    var isEditing: Bool { course != nil }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool {
        validationMessage == nil
    }

    var validationMessage: String? {
        if trimmedName.isEmpty { return "Nhập tên môn học." }
        if meetings.isEmpty { return "Thêm ít nhất một buổi học." }
        if meetings.contains(where: { !$0.isValid }) {
            return "Giờ kết thúc phải sau giờ bắt đầu."
        }
        return nil
    }

    func addMeeting() {
        let last = meetings.last
        meetings.append(
            MeetingDraft(
                weekday: last?.weekday ?? .monday,
                start: last?.start ?? TimeOfDay(hour: 9, minute: 30),
                end: last?.end ?? TimeOfDay(hour: 11, minute: 30)
            )
        )
    }

    func removeMeeting(id: UUID) {
        meetings.removeAll { $0.id == id }
    }

    func save(into context: ModelContext) {
        guard canSave else { return }

        let target = course ?? Course(name: trimmedName)
        if course == nil {
            context.insert(target)
        }

        target.name = trimmedName
        target.code = code.trimmingCharacters(in: .whitespacesAndNewlines)
        target.teacher = teacher.trimmingCharacters(in: .whitespacesAndNewlines)
        target.room = room.trimmingCharacters(in: .whitespacesAndNewlines)
        target.colorHex = colorHex
        target.remindBeforeClass = remindBeforeClass
        target.reminderMinutes = reminderMinutes

        // Thay toàn bộ buổi học: đơn giản hơn đồng bộ từng dòng, và cascade sẽ xóa các buổi cũ.
        target.meetings.forEach(context.delete)
        target.meetings = meetings.map {
            ClassMeeting(weekday: $0.weekday, start: $0.start, end: $0.end)
        }
        context.saveChanges()
    }
}
