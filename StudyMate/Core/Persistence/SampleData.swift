import Foundation
import SwiftData

/// Dữ liệu mẫu giống bản thiết kế, dùng cho Preview, unit test và demo.
/// Ngày giờ được tính tương đối so với `now` để luôn có lịch học hôm nay, bài quá hạn, bài sắp tới...
enum SampleData {
    /// Số phiên Pomodoro 25 phút mỗi ngày, phần tử đầu là hôm nay, lùi dần về 6 ngày trước.
    static let focusSessionsPerDay = [3, 4, 2, 5, 3, 1, 2]
    static let focusSessionMinutes = 25

    static func insert(into context: ModelContext, now: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: now)

        func day(_ offset: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            let date = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            return TimeOfDay(hour: hour, minute: minute).date(on: date, calendar: calendar)
        }

        let dsa = makeCourse(
            "Cấu trúc dữ liệu & Giải thuật", code: "INT2210", teacher: "TS. Trần Thị Hoa", room: "A1-201",
            color: .indigo, days: [.monday, .wednesday, .sunday], from: TimeOfDay(hour: 7), to: TimeOfDay(hour: 9)
        )
        let ios = makeCourse(
            "Lập trình iOS", code: "INT3120", teacher: "GV. Nguyễn Văn Bình", room: "B2-304",
            color: .blue, days: [.monday, .thursday, .sunday], from: TimeOfDay(hour: 9, minute: 30), to: TimeOfDay(hour: 11, minute: 30)
        )
        let math = makeCourse(
            "Toán rời rạc", code: "MAT2302", teacher: "PGS. Lê Minh Tuấn", room: "C3-105",
            color: .orange, days: [.tuesday, .friday, .sunday], from: TimeOfDay(hour: 13), to: TimeOfDay(hour: 15)
        )
        let english = makeCourse(
            "Tiếng Anh chuyên ngành", code: "FLF2104", teacher: "Ms. Sarah Nguyen", room: "Online (Teams)",
            color: .green, days: [.tuesday, .thursday, .saturday, .sunday], from: TimeOfDay(hour: 15, minute: 30), to: TimeOfDay(hour: 17)
        )
        let database = makeCourse(
            "Cơ sở dữ liệu", code: "INT2211", teacher: "ThS. Phạm Quốc Huy", room: "A2-402",
            color: .pink, days: [.wednesday, .friday], from: TimeOfDay(hour: 9, minute: 30), to: TimeOfDay(hour: 11, minute: 30)
        )
        let courses = [dsa, ios, math, english, database]
        courses.forEach(context.insert)

        let erd = Assignment(title: "Thiết kế ERD đồ án", dueDate: day(-1, 17), course: database)
        erd.setCompleted(true, at: day(-1, 15))

        let assignments = [
            Assignment(title: "Quiz chương 4", dueDate: day(-1, 23, 59), priority: .high, course: math),
            Assignment(title: "Bài tập lớn: Cây AVL", notes: "Cài đặt insert, delete và cân bằng cây.",
                       dueDate: day(0, 23, 59), priority: .high, reminderMinutes: 60, course: dsa),
            Assignment(title: "Viết essay Unit 6", dueDate: day(0, 20), course: english),
            Assignment(title: "Báo cáo Lab 3 – SwiftUI", dueDate: day(1, 17), reminderMinutes: 60, course: ios),
            Assignment(title: "Đọc chương 5 – Đồ thị", dueDate: day(3, 7), priority: .low, course: math),
            Assignment(title: "Ôn tập giữa kỳ", dueDate: day(9, 8), priority: .low, course: ios),
            erd,
        ]
        assignments.forEach(context.insert)

        for (offset, count) in focusSessionsPerDay.enumerated() {
            for index in 0..<count {
                let session = FocusSession(
                    startedAt: day(-offset, 8, index * 30),
                    durationSeconds: focusSessionMinutes * 60,
                    course: courses[(offset + index) % courses.count]
                )
                context.insert(session)
            }
        }
    }

    /// Chỉ chèn dữ liệu mẫu khi database đang trống, tránh nhân đôi dữ liệu mỗi lần mở app.
    static func insertIfEmpty(into context: ModelContext, now: Date = .now) {
        let existing = (try? context.fetchCount(FetchDescriptor<Course>())) ?? 0
        guard existing == 0 else { return }
        insert(into: context, now: now)
    }

    private static func makeCourse(
        _ name: String, code: String, teacher: String, room: String,
        color: CourseColor, days: [Weekday], from start: TimeOfDay, to end: TimeOfDay
    ) -> Course {
        let course = Course(name: name, code: code, teacher: teacher, room: room, colorHex: color.hex,
                            remindBeforeClass: true)
        course.meetings = days.map { ClassMeeting(weekday: $0, start: start, end: end) }
        return course
    }
}
