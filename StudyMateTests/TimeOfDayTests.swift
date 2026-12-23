import Foundation
import Testing
@testable import StudyMate

struct TimeOfDayTests {
    @Test func splitsTotalMinutesIntoHourAndMinute() {
        let time = TimeOfDay(totalMinutes: 570)
        #expect(time.hour == 9)
        #expect(time.minute == 30)
    }

    @Test(arguments: [(0, "00:00"), (65, "01:05"), (570, "09:30"), (1439, "23:59")])
    func formatsAsTwoDigitHourAndMinute(totalMinutes: Int, expected: String) {
        #expect(TimeOfDay(totalMinutes: totalMinutes).formatted == expected)
    }

    @Test func clampsOutOfRangeValues() {
        #expect(TimeOfDay(totalMinutes: -10).totalMinutes == 0)
        #expect(TimeOfDay(totalMinutes: 2000).totalMinutes == 1439)
    }

    @Test func convertsToAndFromDate() {
        let calendar = TestSupport.calendar
        let day = TestSupport.date(2026, 12, 21)
        let time = TimeOfDay(hour: 13, minute: 45)

        let date = time.date(on: day, calendar: calendar)

        #expect(date == TestSupport.date(2026, 12, 21, 13, 45))
        #expect(TimeOfDay(date: date, calendar: calendar) == time)
    }

    @Test func comparesByTotalMinutes() {
        #expect(TimeOfDay(hour: 7) < TimeOfDay(hour: 9, minute: 30))
        #expect([TimeOfDay(hour: 15), TimeOfDay(hour: 7)].sorted() == [TimeOfDay(hour: 7), TimeOfDay(hour: 15)])
    }
}
