import Foundation
import SwiftData
import Testing
@testable import StudyMate

struct PersistenceTests {
    @Test func savesAndFetchesCourseWithMeetings() throws {
        let container = try TestSupport.makeContainer()
        let context = container.mainContext
        let course = Course(name: "Toán rời rạc", room: "C3-105", colorHex: CourseColor.orange.hex)
        context.insert(course)
        course.meetings = [ClassMeeting(weekday: .tuesday, start: TimeOfDay(hour: 13), end: TimeOfDay(hour: 15))]
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Course>())

        #expect(fetched.count == 1)
        #expect(fetched.first?.meetings.count == 1)
        #expect(fetched.first?.meetings.first?.course?.name == "Toán rời rạc")
    }

    @Test func deletingCourseCascadesMeetingsButKeepsHistory() throws {
        let container = try TestSupport.makeContainer()
        let context = container.mainContext
        let course = Course(name: "Lập trình iOS")
        context.insert(course)
        course.meetings = [
            ClassMeeting(weekday: .monday, start: TimeOfDay(hour: 9), end: TimeOfDay(hour: 11)),
            ClassMeeting(weekday: .thursday, start: TimeOfDay(hour: 9), end: TimeOfDay(hour: 11)),
        ]
        let assignment = Assignment(title: "Lab 3", dueDate: .now, course: course)
        let session = FocusSession(startedAt: .now, durationSeconds: 1500, course: course)
        context.insert(assignment)
        context.insert(session)
        try context.save()

        context.delete(course)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<Course>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<ClassMeeting>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<Assignment>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<FocusSession>()) == 1)
        #expect(assignment.course == nil)
        #expect(session.course == nil)
    }

    @Test func filtersMeetingsByWeekdayWithPredicate() throws {
        let container = try TestSupport.makeContainer()
        let context = container.mainContext
        let course = Course(name: "Cơ sở dữ liệu")
        context.insert(course)
        course.meetings = [
            ClassMeeting(weekday: .wednesday, start: TimeOfDay(hour: 9), end: TimeOfDay(hour: 11)),
            ClassMeeting(weekday: .friday, start: TimeOfDay(hour: 9), end: TimeOfDay(hour: 11)),
        ]
        try context.save()

        let friday = Weekday.friday.rawValue
        let descriptor = FetchDescriptor<ClassMeeting>(predicate: #Predicate { $0.weekdayRaw == friday })

        #expect(try context.fetchCount(descriptor) == 1)
    }

    @Test func sampleDataMatchesDesign() throws {
        let container = try TestSupport.makeContainer()
        let context = container.mainContext
        let now = TestSupport.date(2026, 12, 20, 9)

        SampleData.insert(into: context, now: now, calendar: TestSupport.calendar)

        let assignments = try context.fetch(FetchDescriptor<Assignment>())
        let sessions = try context.fetch(FetchDescriptor<FocusSession>())
        let startOfToday = TestSupport.calendar.startOfDay(for: now)
        let todaySessions = sessions.filter { $0.startedAt >= startOfToday }

        #expect(try context.fetchCount(FetchDescriptor<Course>()) == 5)
        #expect(assignments.filter { $0.isOverdue(now: now) }.count == 1)
        #expect(assignments.filter(\.isCompleted).count == 1)
        #expect(sessions.count == SampleData.focusSessionsPerDay.reduce(0, +))
        #expect(todaySessions.reduce(0) { $0 + $1.durationSeconds } == 75 * 60)
    }

    @Test func insertIfEmptyDoesNotDuplicateData() throws {
        let container = try TestSupport.makeContainer()
        let context = container.mainContext

        SampleData.insertIfEmpty(into: context)
        SampleData.insertIfEmpty(into: context)

        #expect(try context.fetchCount(FetchDescriptor<Course>()) == 5)
    }
}
