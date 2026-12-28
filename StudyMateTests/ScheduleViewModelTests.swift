import Foundation
import SwiftData
import Testing
@testable import StudyMate

struct ScheduleViewModelTests {
    /// 28/12/2026 là Thứ 2; 22:38 nằm sau mọi buổi học mẫu trong ngày.
    private let mondayEvening = TestSupport.date(2026, 12, 28, 22, 38)
    private let mondayMorning = TestSupport.date(2026, 12, 28, 9, 0)

    @Test func weekStartsOnMondayAndContainsSelectedDay() {
        let viewModel = ScheduleViewModel(now: mondayEvening, calendar: TestSupport.calendar)

        #expect(viewModel.weekDates.count == 7)
        #expect(viewModel.weekDates.first == TestSupport.date(2026, 12, 28))
        #expect(viewModel.weekDates.last == TestSupport.date(2027, 1, 3))
        #expect(viewModel.isSelected(mondayEvening))
    }

    @Test func swipeChangesWeekAndKeepsWeekday() {
        let viewModel = ScheduleViewModel(now: mondayEvening, calendar: TestSupport.calendar)

        viewModel.goToNextWeek()
        #expect(viewModel.selectedDate == TestSupport.date(2027, 1, 4))

        viewModel.goToPreviousWeek()
        viewModel.goToPreviousWeek()
        #expect(viewModel.selectedDate == TestSupport.date(2026, 12, 21))
    }

    @Test func filtersAndSortsMeetingsBySelectedWeekday() throws {
        let (container, meetings) = try makeSampleMeetings()
        _ = container
        let viewModel = ScheduleViewModel(now: mondayEvening, calendar: TestSupport.calendar)

        let monday = viewModel.meetings(on: TestSupport.date(2026, 12, 28), from: meetings)
        #expect(monday.map(\.startTime.formatted) == ["07:00", "09:30"])
        #expect(monday.map { $0.course?.name } == ["Cấu trúc dữ liệu & Giải thuật", "Lập trình iOS"])

        let saturday = viewModel.meetings(on: TestSupport.date(2027, 1, 2), from: meetings)
        #expect(saturday.map { $0.course?.name } == ["Tiếng Anh chuyên ngành"])
    }

    @Test func marksPastOngoingAndUpcomingMeetings() throws {
        let (container, meetings) = try makeSampleMeetings()
        _ = container
        let viewModel = ScheduleViewModel(now: mondayMorning, calendar: TestSupport.calendar)
        let monday = TestSupport.date(2026, 12, 28)
        let dayMeetings = viewModel.meetings(on: monday, from: meetings)

        #expect(viewModel.status(of: dayMeetings[0], on: monday, now: mondayMorning) == .past)
        #expect(viewModel.status(of: dayMeetings[1], on: monday, now: mondayMorning) == .upcoming)
        #expect(viewModel.status(of: dayMeetings[1], on: monday, now: TestSupport.date(2026, 12, 28, 10)) == .ongoing)
    }

    @Test func highlightsNextMeetingOnToday() throws {
        let (container, meetings) = try makeSampleMeetings()
        _ = container
        let viewModel = ScheduleViewModel(now: mondayMorning, calendar: TestSupport.calendar)
        let monday = TestSupport.date(2026, 12, 28)

        let highlighted = viewModel.highlightedMeeting(on: monday, from: meetings, now: mondayMorning)
        #expect(highlighted?.course?.name == "Lập trình iOS")

        let noneLeft = viewModel.highlightedMeeting(on: monday, from: meetings, now: mondayEvening)
        #expect(noneLeft == nil)
    }

    @Test func nowLineAppearsOnlyWhenViewingToday() throws {
        let (container, meetings) = try makeSampleMeetings()
        _ = container
        let viewModel = ScheduleViewModel(now: mondayMorning, calendar: TestSupport.calendar)
        let monday = TestSupport.date(2026, 12, 28)
        let dayMeetings = viewModel.meetings(on: monday, from: meetings)

        #expect(viewModel.nowLineIndex(in: dayMeetings, on: monday, now: mondayMorning) == 1)
        #expect(viewModel.nowLineIndex(in: dayMeetings, on: monday, now: mondayEvening) == 2)
        #expect(viewModel.nowLineIndex(in: dayMeetings, on: TestSupport.date(2026, 12, 29), now: mondayMorning) == nil)
    }

    private func makeSampleMeetings() throws -> (ModelContainer, [ClassMeeting]) {
        let container = try TestSupport.makeContainer()
        SampleData.insert(into: container.mainContext, now: mondayMorning, calendar: TestSupport.calendar)
        let meetings = try container.mainContext.fetch(FetchDescriptor<ClassMeeting>())
        return (container, meetings)
    }
}
