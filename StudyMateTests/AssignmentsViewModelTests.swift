import Foundation
import SwiftData
import Testing
@testable import StudyMate

struct AssignmentsViewModelTests {
    /// 29/12/2026 là Thứ 3, tuần kết thúc vào Chủ nhật 03/01/2027.
    private let now = TestSupport.date(2026, 12, 29, 12)
    private let viewModel = AssignmentsViewModel(calendar: TestSupport.calendar)

    // MARK: - Nhóm theo hạn

    @Test func groupsByCalendarDayAroundMidnight() {
        #expect(group(due: TestSupport.date(2026, 12, 29, 23, 59)) == .today)
        #expect(group(due: TestSupport.date(2026, 12, 30, 0, 0)) == .tomorrow)
        #expect(group(due: TestSupport.date(2026, 12, 30, 23, 59)) == .tomorrow)
        #expect(group(due: TestSupport.date(2026, 12, 31, 0, 0)) == .thisWeek)
    }

    @Test func tomorrowIsDecidedByDateNotBy24Hours() {
        let lateNight = TestSupport.date(2026, 12, 29, 23, 50)
        let tenMinutesLater = Assignment(title: "Quiz", dueDate: TestSupport.date(2026, 12, 30, 0, 5))
        #expect(viewModel.group(for: tenMinutesLater, now: lateNight) == .tomorrow)
    }

    @Test func weekEndsOnSundayEvenAcrossNewYear() {
        #expect(group(due: TestSupport.date(2027, 1, 3, 23, 59)) == .thisWeek)
        #expect(group(due: TestSupport.date(2027, 1, 4, 0, 0)) == .later)
    }

    @Test func overdueStartsRightAfterDueTime() {
        #expect(group(due: TestSupport.date(2026, 12, 29, 11, 59)) == .overdue)
        #expect(group(due: now) == .today)
    }

    @Test func completedAssignmentIsNeverOverdue() {
        let assignment = Assignment(title: "Lab", dueDate: TestSupport.date(2026, 12, 1))
        assignment.setCompleted(true, at: now)
        #expect(viewModel.group(for: assignment, now: now) == .completed)
    }

    @Test func sectionsAreOrderedAndSkipEmptyGroups() {
        let later = Assignment(title: "Sau", dueDate: TestSupport.date(2027, 2, 1))
        let evening = Assignment(title: "Tối", dueDate: TestSupport.date(2026, 12, 29, 20))
        let afternoon = Assignment(title: "Chiều", dueDate: TestSupport.date(2026, 12, 29, 15))

        let sections = viewModel.sections(from: [later, evening, afternoon], now: now)

        #expect(sections.map(\.group) == [.today, .later])
        #expect(sections.first?.assignments.map(\.title) == ["Chiều", "Tối"])
    }

    @Test func higherPriorityComesFirstWhenDueAtTheSameTime() {
        let due = TestSupport.date(2026, 12, 29, 20)
        let low = Assignment(title: "Thấp", dueDate: due, priority: .low)
        let high = Assignment(title: "Cao", dueDate: due, priority: .high)

        #expect(viewModel.sections(from: [low, high], now: now).first?.assignments.map(\.title) == ["Cao", "Thấp"])
    }

    // MARK: - Lọc

    @Test(arguments: [
        (AssignmentFilter.all, 7),
        (.upcoming, 5),
        (.overdue, 1),
        (.completed, 1),
    ])
    func filtersSampleData(filter: AssignmentFilter, expectedCount: Int) throws {
        let (container, assignments) = try makeSampleAssignments()
        viewModel.filter = filter

        let visible = viewModel.visibleSections(from: assignments, now: now).flatMap(\.assignments)

        #expect(visible.count == expectedCount)
        #expect(viewModel.overdueCount(in: assignments, now: now) == 1)
        withExtendedLifetime(container) {}
    }

    // MARK: - Tìm kiếm

    @Test(arguments: [
        ("đồ thị", ["Đọc chương 5 – Đồ thị"]),
        ("do thi", ["Đọc chương 5 – Đồ thị"]),
        ("  LAB 3 ", ["Báo cáo Lab 3 – SwiftUI"]),
        ("cân bằng", ["Bài tập lớn: Cây AVL"]),
        ("tieng anh", ["Viết essay Unit 6"]),
        ("không tồn tại", []),
    ])
    func searchesTitleNotesAndCourseIgnoringDiacritics(query: String, expected: [String]) throws {
        let (container, assignments) = try makeSampleAssignments()
        viewModel.searchText = query

        let titles = viewModel.visibleSections(from: assignments, now: now).flatMap(\.assignments).map(\.title)

        #expect(titles == expected)
        withExtendedLifetime(container) {}
    }

    @Test func searchAndFilterAreCombined() throws {
        let (container, assignments) = try makeSampleAssignments()
        viewModel.searchText = "toán rời rạc"
        viewModel.filter = .overdue

        let titles = viewModel.visibleSections(from: assignments, now: now).flatMap(\.assignments).map(\.title)

        #expect(titles == ["Quiz chương 4"])
        withExtendedLifetime(container) {}
    }

    // MARK: - Hiển thị hạn nộp

    @Test func formatsDueTextRelativeToToday() {
        #expect(dueText(TestSupport.date(2026, 12, 28, 23, 59)) == "Hôm qua, 23:59")
        #expect(dueText(TestSupport.date(2026, 12, 29, 20)) == "20:00")
        #expect(dueText(TestSupport.date(2026, 12, 30, 17)) == "Ngày mai, 17:00")
        #expect(dueText(TestSupport.date(2027, 1, 3, 7)) == "Chủ nhật, 07:00")
        #expect(dueText(TestSupport.date(2027, 1, 7, 8)) == "07/01, 08:00")
        #expect(dueText(TestSupport.date(2026, 12, 20, 8)) == "20/12, 08:00")
    }

    // MARK: - Helper

    private func group(due: Date) -> AssignmentGroup {
        viewModel.group(for: Assignment(title: "Bài", dueDate: due), now: now)
    }

    private func dueText(_ due: Date) -> String {
        viewModel.dueText(for: Assignment(title: "Bài", dueDate: due), now: now)
    }

    private func makeSampleAssignments() throws -> (ModelContainer, [Assignment]) {
        let container = try TestSupport.makeContainer()
        SampleData.insert(into: container.mainContext, now: now, calendar: TestSupport.calendar)
        return (container, try container.mainContext.fetch(FetchDescriptor<Assignment>()))
    }
}
