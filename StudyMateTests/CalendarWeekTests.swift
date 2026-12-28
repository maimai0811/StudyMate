import Foundation
import Testing
@testable import StudyMate

struct CalendarWeekTests {
    @Test func weekContainingSundayStartsOnPreviousMonday() {
        let calendar = TestSupport.calendar
        // 20/12/2026 là Chủ nhật.
        let start = calendar.startOfWeek(containing: TestSupport.date(2026, 12, 20, 15))
        #expect(start == TestSupport.date(2026, 12, 14))
        #expect(calendar.daysOfWeek(containing: TestSupport.date(2026, 12, 20)).count == 7)
    }
}
