import Foundation

@Observable
final class ScheduleViewModel {
    var mode: ScheduleMode = .day
    var selectedDate: Date
    var isPresentingNewCourse = false
    var courseToEdit: Course?
    var courseToDelete: Course?

    let calendar: Calendar

    init(now: Date = .now, calendar: Calendar = .studyMate) {
        self.calendar = calendar
        self.selectedDate = calendar.startOfDay(for: now)
    }

    var weekDates: [Date] {
        calendar.daysOfWeek(containing: selectedDate)
    }

    func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }

    func isToday(_ date: Date, now: Date = .now) -> Bool {
        calendar.isDate(date, inSameDayAs: now)
    }

    func select(_ date: Date) {
        selectedDate = calendar.startOfDay(for: date)
    }

    func goToPreviousWeek() {
        selectedDate = calendar.addingWeeks(-1, to: selectedDate)
    }

    func goToNextWeek() {
        selectedDate = calendar.addingWeeks(1, to: selectedDate)
    }

    func meetings(on date: Date, from meetings: [ClassMeeting]) -> [ClassMeeting] {
        let weekday = Weekday(date: date, calendar: calendar)
        return meetings
            .filter { $0.weekday == weekday }
            .sorted { $0.startMinute < $1.startMinute }
    }

    func hasMeetings(on date: Date, from meetings: [ClassMeeting]) -> Bool {
        let weekday = Weekday(date: date, calendar: calendar)
        return meetings.contains { $0.weekday == weekday }
    }

    func status(of meeting: ClassMeeting, on date: Date, now: Date) -> MeetingStatus {
        if calendar.isDate(date, inSameDayAs: now) {
            let nowMinutes = TimeOfDay(date: now, calendar: calendar).totalMinutes
            if meeting.endMinute <= nowMinutes { return .past }
            if meeting.startMinute <= nowMinutes { return .ongoing }
            return .upcoming
        }
        return date < calendar.startOfDay(for: now) ? .past : .upcoming
    }

    /// Buổi “tiếp theo”: buổi đang diễn ra, nếu không có thì buổi sắp tới gần nhất.
    func highlightedMeeting(on date: Date, from meetings: [ClassMeeting], now: Date) -> ClassMeeting? {
        let dayMeetings = self.meetings(on: date, from: meetings)
        if let ongoing = dayMeetings.first(where: { status(of: $0, on: date, now: now) == .ongoing }) {
            return ongoing
        }
        return dayMeetings.first { status(of: $0, on: date, now: now) == .upcoming }
    }

    /// Vị trí chèn vạch “bây giờ” trong danh sách buổi học của ngày. `nil` nếu không phải hôm nay.
    func nowLineIndex(in meetings: [ClassMeeting], on date: Date, now: Date) -> Int? {
        guard calendar.isDate(date, inSameDayAs: now) else { return nil }
        let nowMinutes = TimeOfDay(date: now, calendar: calendar).totalMinutes
        return meetings.firstIndex { $0.startMinute > nowMinutes } ?? meetings.count
    }
}
