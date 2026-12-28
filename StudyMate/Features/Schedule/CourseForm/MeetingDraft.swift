import Foundation

/// Bản nháp một buổi học trên form. Chỉ ghi vào SwiftData khi người dùng bấm Lưu.
struct MeetingDraft: Identifiable, Equatable {
    let id: UUID
    var weekday: Weekday
    var start: TimeOfDay
    var end: TimeOfDay

    init(
        id: UUID = UUID(),
        weekday: Weekday = .monday,
        start: TimeOfDay = TimeOfDay(hour: 9, minute: 30),
        end: TimeOfDay = TimeOfDay(hour: 11, minute: 30)
    ) {
        self.id = id
        self.weekday = weekday
        self.start = start
        self.end = end
    }

    init(meeting: ClassMeeting) {
        self.init(weekday: meeting.weekday, start: meeting.startTime, end: meeting.endTime)
    }

    var isValid: Bool { end > start }

    var timeRangeText: String { "\(start.formatted) – \(end.formatted)" }
}
