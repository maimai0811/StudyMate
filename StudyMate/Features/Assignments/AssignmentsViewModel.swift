import Foundation

@Observable
final class AssignmentsViewModel {
    var filter: AssignmentFilter = .all
    var searchText = ""
    var isPresentingNewAssignment = false
    var assignmentToEdit: Assignment?

    let calendar: Calendar

    init(calendar: Calendar = .studyMate) {
        self.calendar = calendar
    }

    /// Các nhóm hiển thị trên màn hình sau khi áp dụng bộ lọc và từ khóa tìm kiếm.
    func visibleSections(from assignments: [Assignment], now: Date) -> [AssignmentSection] {
        let matching = assignments.filter { filter.includes($0, now: now) && matchesSearch($0) }
        return sections(from: matching, now: now)
    }

    func overdueCount(in assignments: [Assignment], now: Date) -> Int {
        assignments.count { $0.isOverdue(now: now) }
    }

    private func matchesSearch(_ assignment: Assignment) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).searchNormalized
        guard !query.isEmpty else { return true }
        return [assignment.title, assignment.notes, assignment.course?.name ?? ""]
            .contains { $0.searchNormalized.contains(query) }
    }

    func group(for assignment: Assignment, now: Date) -> AssignmentGroup {
        if assignment.isCompleted { return .completed }
        if assignment.isOverdue(now: now) { return .overdue }

        switch dayOffset(of: assignment.dueDate, from: now) {
        case 0: return .today
        case 1: return .tomorrow
        default:
            let isSameWeek = calendar.startOfWeek(containing: assignment.dueDate) == calendar.startOfWeek(containing: now)
            return isSameWeek ? .thisWeek : .later
        }
    }

    /// Các nhóm có bài tập, đã sắp xếp. Bài chưa xong xếp theo hạn gần nhất, bài đã xong xếp theo lúc hoàn thành mới nhất.
    func sections(from assignments: [Assignment], now: Date) -> [AssignmentSection] {
        let grouped = Dictionary(grouping: assignments) { group(for: $0, now: now) }

        return AssignmentGroup.allCases.compactMap { group in
            guard let items = grouped[group] else { return nil }
            let sorted = group == .completed
                ? items.sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
                : items.sorted { ($0.dueDate, $1.priorityRaw) < ($1.dueDate, $0.priorityRaw) }
            return AssignmentSection(group: group, assignments: sorted)
        }
    }

    func dueText(for assignment: Assignment, now: Date) -> String {
        if assignment.isCompleted { return "Đã xong" }

        let dueDate = assignment.dueDate
        let time = TimeOfDay(date: dueDate, calendar: calendar).formatted

        switch dayOffset(of: dueDate, from: now) {
        case -1: return "Hôm qua, \(time)"
        case 0: return time
        case 1: return "Ngày mai, \(time)"
        case 2...6: return "\(Weekday(date: dueDate, calendar: calendar).fullName), \(time)"
        default:
            let parts = calendar.dateComponents([.day, .month], from: dueDate)
            return String(format: "%02d/%02d, %@", parts.day ?? 0, parts.month ?? 0, time)
        }
    }

    /// Số ngày lịch giữa hai thời điểm, tính theo ranh giới nửa đêm chứ không phải theo 24 giờ.
    private func dayOffset(of date: Date, from now: Date) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
    }
}
