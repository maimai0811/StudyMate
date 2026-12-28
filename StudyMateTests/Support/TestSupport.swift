import Foundation
import SwiftData
@testable import StudyMate

enum TestSupport {
    /// Lịch cố định để kết quả test không phụ thuộc vào múi giờ của máy chạy test.
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh") ?? .gmt
        calendar.firstWeekday = Weekday.monday.rawValue
        return calendar
    }()

    static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        let components = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)
        guard let date = calendar.date(from: components) else {
            preconditionFailure("Ngày không hợp lệ: \(components)")
        }
        return date
    }

    static func makeContainer() throws -> ModelContainer {
        try AppModelContainer.make(inMemory: true)
    }
}
