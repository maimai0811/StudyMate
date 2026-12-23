import Foundation
import SwiftData

@Model
final class Course {
    var id: UUID = UUID()
    var name: String = ""
    var code: String = ""
    var teacher: String = ""
    var room: String = ""
    var colorHex: String = "#5856D6"
    var remindBeforeClass: Bool = false
    var reminderMinutes: Int = 15
    var createdAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \ClassMeeting.course)
    var meetings: [ClassMeeting] = []

    // Xóa môn học vẫn giữ bài tập và phiên học để không mất lịch sử thống kê.
    @Relationship(deleteRule: .nullify, inverse: \Assignment.course)
    var assignments: [Assignment] = []

    @Relationship(deleteRule: .nullify, inverse: \FocusSession.course)
    var focusSessions: [FocusSession] = []

    init(
        name: String,
        code: String = "",
        teacher: String = "",
        room: String = "",
        colorHex: String = "#5856D6",
        remindBeforeClass: Bool = false,
        reminderMinutes: Int = 15
    ) {
        self.name = name
        self.code = code
        self.teacher = teacher
        self.room = room
        self.colorHex = colorHex
        self.remindBeforeClass = remindBeforeClass
        self.reminderMinutes = reminderMinutes
    }

    /// Các buổi học theo thứ tự trong tuần (Thứ 2 → Chủ nhật), cùng ngày thì theo giờ bắt đầu.
    var sortedMeetings: [ClassMeeting] {
        meetings.sorted {
            ($0.weekday.mondayFirstIndex, $0.startMinute) < ($1.weekday.mondayFirstIndex, $1.startMinute)
        }
    }
}
