import Foundation
import Testing
@testable import StudyMate

struct WeekdayTests {
    @Test func vietnameseNamesMatchRawValues() {
        #expect(Weekday.monday.shortName == "T2")
        #expect(Weekday.saturday.shortName == "T7")
        #expect(Weekday.sunday.shortName == "CN")
        #expect(Weekday.wednesday.fullName == "Thứ 4")
        #expect(Weekday.sunday.fullName == "Chủ nhật")
    }

    @Test func weekStartsOnMonday() {
        #expect(Weekday.mondayFirst.first == .monday)
        #expect(Weekday.mondayFirst.last == .sunday)
        #expect(Weekday.mondayFirst.map(\.mondayFirstIndex) == Array(0...6))
    }

    @Test func readsWeekdayFromDate() {
        // 20/12/2026 là Chủ nhật, 21/12/2026 là Thứ 2.
        #expect(Weekday(date: TestSupport.date(2026, 12, 20), calendar: TestSupport.calendar) == .sunday)
        #expect(Weekday(date: TestSupport.date(2026, 12, 21), calendar: TestSupport.calendar) == .monday)
    }
}
