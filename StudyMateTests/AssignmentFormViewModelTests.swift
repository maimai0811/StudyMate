import Foundation
import SwiftData
import Testing
@testable import StudyMate

struct AssignmentFormViewModelTests {
    private let now = TestSupport.date(2026, 12, 29, 12)

    @Test func newAssignmentDefaultsToTomorrowAfternoon() {
        let viewModel = AssignmentFormViewModel(now: now, calendar: TestSupport.calendar)

        #expect(viewModel.dueDate == TestSupport.date(2026, 12, 30, 17))
        #expect(viewModel.priority == .medium)
        #expect(!viewModel.isEditing)
    }

    @Test func cannotSaveWhenTitleIsBlank() throws {
        let container = try TestSupport.makeContainer()
        let viewModel = AssignmentFormViewModel(now: now, calendar: TestSupport.calendar)
        viewModel.title = "  \n"

        viewModel.save(into: container.mainContext)

        #expect(!viewModel.canSave)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Assignment>()) == 0)
    }

    @Test func savesNewAssignmentLinkedToCourse() throws {
        let container = try TestSupport.makeContainer()
        let course = Course(name: "Lập trình iOS")
        container.mainContext.insert(course)

        let viewModel = AssignmentFormViewModel(now: now, calendar: TestSupport.calendar)
        viewModel.title = " Báo cáo Lab 3 "
        viewModel.course = course
        viewModel.priority = .high
        viewModel.save(into: container.mainContext)
        #expect(!container.mainContext.hasChanges, "Bấm Lưu phải ghi ngay, không chờ autosave")

        let saved = try #require(try container.mainContext.fetch(FetchDescriptor<Assignment>()).first)
        #expect(saved.title == "Báo cáo Lab 3")
        #expect(saved.priority == .high)
        #expect(saved.reminderMinutes == 60)
        #expect(saved.course?.name == "Lập trình iOS")
        #expect(course.assignments.count == 1)
    }

    @Test func editingUpdatesInPlaceAndCanTurnOffReminder() throws {
        let container = try TestSupport.makeContainer()
        let assignment = Assignment(title: "Lab 3", notes: "Nộp PDF", dueDate: now, priority: .high, reminderMinutes: 30)
        container.mainContext.insert(assignment)

        let viewModel = AssignmentFormViewModel(assignment: assignment, now: now, calendar: TestSupport.calendar)
        #expect(viewModel.notes == "Nộp PDF")
        #expect(viewModel.reminderMinutes == 30)

        viewModel.title = "Lab 4"
        viewModel.hasReminder = false
        #expect(assignment.title == "Lab 3", "Chưa bấm Lưu thì model không được đổi")

        viewModel.save(into: container.mainContext)

        #expect(assignment.title == "Lab 4")
        #expect(assignment.reminderMinutes == nil)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Assignment>()) == 1)
    }
}
