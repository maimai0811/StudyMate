import Foundation
import SwiftData
import Testing
@testable import StudyMate

struct CourseFormViewModelTests {
    @Test func cannotSaveWhenNameIsBlank() {
        let viewModel = CourseFormViewModel()
        viewModel.name = "   "
        #expect(!viewModel.canSave)
        #expect(viewModel.validationMessage == "Nhập tên môn học.")
    }

    @Test func cannotSaveWhenMeetingEndsBeforeItStarts() {
        let viewModel = CourseFormViewModel()
        viewModel.name = "Lập trình iOS"
        viewModel.meetings[0].end = TimeOfDay(hour: 9)
        #expect(!viewModel.canSave)
        #expect(viewModel.validationMessage == "Giờ kết thúc phải sau giờ bắt đầu.")
    }

    @Test func cannotSaveWhenThereAreNoMeetings() {
        let viewModel = CourseFormViewModel()
        viewModel.name = "Lập trình iOS"
        viewModel.meetings = []
        #expect(!viewModel.canSave)
    }

    @Test func savesNewCourseWithMeetings() throws {
        let container = try TestSupport.makeContainer()
        let viewModel = CourseFormViewModel()
        viewModel.name = "  Lập trình iOS "
        viewModel.room = "B2-304"
        viewModel.colorHex = CourseColor.blue.hex
        viewModel.meetings = [
            MeetingDraft(weekday: .monday, start: TimeOfDay(hour: 9, minute: 30), end: TimeOfDay(hour: 11, minute: 30)),
            MeetingDraft(weekday: .thursday, start: TimeOfDay(hour: 9, minute: 30), end: TimeOfDay(hour: 11, minute: 30)),
        ]

        viewModel.save(into: container.mainContext)
        try container.mainContext.save()

        let courses = try container.mainContext.fetch(FetchDescriptor<Course>())
        #expect(courses.count == 1)
        #expect(courses.first?.name == "Lập trình iOS")
        #expect(courses.first?.meetings.count == 2)
        #expect(courses.first?.colorHex == CourseColor.blue.hex)
    }

    @Test func editingReplacesMeetingsAndKeepsCourseIdentity() throws {
        let container = try TestSupport.makeContainer()
        let course = Course(name: "Toán rời rạc")
        container.mainContext.insert(course)
        course.meetings = [ClassMeeting(weekday: .tuesday, start: TimeOfDay(hour: 13), end: TimeOfDay(hour: 15))]
        try container.mainContext.save()

        let viewModel = CourseFormViewModel(course: course)
        viewModel.name = "Toán rời rạc nâng cao"
        viewModel.meetings = [MeetingDraft(weekday: .friday, start: TimeOfDay(hour: 7), end: TimeOfDay(hour: 9))]
        viewModel.save(into: container.mainContext)
        try container.mainContext.save()

        #expect(course.name == "Toán rời rạc nâng cao")
        #expect(course.meetings.count == 1)
        #expect(course.meetings.first?.weekday == .friday)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<ClassMeeting>()) == 1)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Course>()) == 1)
    }
}
