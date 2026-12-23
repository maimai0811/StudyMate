import Foundation
import SwiftData
import Testing
@testable import StudyMate

struct ModelTests {
    @Test func classMeetingExposesTypedValues() {
        let meeting = ClassMeeting(weekday: .thursday, start: TimeOfDay(hour: 9, minute: 30), end: TimeOfDay(hour: 11, minute: 30))

        #expect(meeting.weekday == .thursday)
        #expect(meeting.weekdayRaw == 5)
        #expect(meeting.durationMinutes == 120)
        #expect(meeting.timeRangeText == "09:30 – 11:30")
        #expect(meeting.isValid)

        meeting.endTime = TimeOfDay(hour: 9)
        #expect(!meeting.isValid)
    }

    @Test func courseSortsMeetingsFromMondayToSunday() throws {
        let container = try TestSupport.makeContainer()
        let course = Course(name: "Lập trình iOS")
        container.mainContext.insert(course)
        course.meetings = [
            ClassMeeting(weekday: .sunday, start: TimeOfDay(hour: 7), end: TimeOfDay(hour: 9)),
            ClassMeeting(weekday: .monday, start: TimeOfDay(hour: 13), end: TimeOfDay(hour: 15)),
            ClassMeeting(weekday: .monday, start: TimeOfDay(hour: 7), end: TimeOfDay(hour: 9)),
        ]

        let order = course.sortedMeetings.map { "\($0.weekday.shortName) \($0.startTime.formatted)" }

        #expect(order == ["T2 07:00", "T2 13:00", "CN 07:00"])
    }

    @Test func assignmentStoresPriorityAsRawValue() {
        let assignment = Assignment(title: "Quiz", dueDate: .now, priority: .high)
        #expect(assignment.priorityRaw == 2)

        assignment.priority = .low
        #expect(assignment.priorityRaw == 0)
        #expect(Priority.low < Priority.high)
    }

    @Test func assignmentIsOverdueOnlyWhenPastDueAndNotCompleted() {
        let now = TestSupport.date(2026, 12, 21, 12)
        let assignment = Assignment(title: "Quiz", dueDate: TestSupport.date(2026, 12, 21, 9))

        #expect(assignment.isOverdue(now: now))

        assignment.setCompleted(true, at: now)
        #expect(!assignment.isOverdue(now: now))

        let upcoming = Assignment(title: "Lab", dueDate: TestSupport.date(2026, 12, 22, 9))
        #expect(!upcoming.isOverdue(now: now))
    }

    @Test func togglingCompletionUpdatesCompletedAt() {
        let doneAt = TestSupport.date(2026, 12, 21, 10)
        let assignment = Assignment(title: "Lab", dueDate: .now)

        assignment.setCompleted(true, at: doneAt)
        #expect(assignment.isCompleted)
        #expect(assignment.completedAt == doneAt)

        assignment.setCompleted(false)
        #expect(!assignment.isCompleted)
        #expect(assignment.completedAt == nil)
    }

    @Test func focusSessionComputesEndAndKind() {
        let start = TestSupport.date(2026, 12, 21, 8)
        let session = FocusSession(startedAt: start, durationSeconds: 25 * 60, kind: .shortBreak)

        #expect(session.kind == .shortBreak)
        #expect(session.kindRaw == "shortBreak")
        #expect(session.endedAt == TestSupport.date(2026, 12, 21, 8, 25))
    }
}
