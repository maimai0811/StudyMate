import Foundation

extension Calendar {
    /// Tuần trong app luôn bắt đầu từ Thứ 2, không phụ thuộc cài đặt vùng của máy.
    static var studyMate: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = Weekday.monday.rawValue
        calendar.locale = Locale(identifier: "vi_VN")
        return calendar
    }

    func startOfWeek(containing date: Date) -> Date {
        let weekday = Weekday(date: date, calendar: self)
        let start = startOfDay(for: date)
        return self.date(byAdding: .day, value: -weekday.mondayFirstIndex, to: start) ?? start
    }

    func daysOfWeek(containing date: Date) -> [Date] {
        let start = startOfWeek(containing: date)
        return (0..<7).compactMap { self.date(byAdding: .day, value: $0, to: start) }
    }

    func addingWeeks(_ weeks: Int, to date: Date) -> Date {
        self.date(byAdding: .weekOfYear, value: weeks, to: date) ?? date
    }
}
