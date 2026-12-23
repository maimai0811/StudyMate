import Foundation
import SwiftData

/// Một buổi học lặp lại hằng tuần của môn học, ví dụ “Thứ 2, 09:30 – 11:30”.
@Model
final class ClassMeeting {
    // Lưu raw value thay vì enum để dùng được trong #Predicate.
    var weekdayRaw: Int = 2
    var startMinute: Int = 0
    var endMinute: Int = 0
    var course: Course?

    init(weekday: Weekday, start: TimeOfDay, end: TimeOfDay) {
        self.weekdayRaw = weekday.rawValue
        self.startMinute = start.totalMinutes
        self.endMinute = end.totalMinutes
    }

    var weekday: Weekday {
        get { Weekday(rawValue: weekdayRaw) ?? .monday }
        set { weekdayRaw = newValue.rawValue }
    }

    var startTime: TimeOfDay {
        get { TimeOfDay(totalMinutes: startMinute) }
        set { startMinute = newValue.totalMinutes }
    }

    var endTime: TimeOfDay {
        get { TimeOfDay(totalMinutes: endMinute) }
        set { endMinute = newValue.totalMinutes }
    }

    var durationMinutes: Int { endMinute - startMinute }

    var isValid: Bool { endMinute > startMinute }

    /// Dạng `09:30 – 11:30`.
    var timeRangeText: String { "\(startTime.formatted) – \(endTime.formatted)" }
}
