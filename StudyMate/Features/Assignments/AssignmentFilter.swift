import Foundation

enum AssignmentFilter: String, CaseIterable, Identifiable {
    case all, upcoming, overdue, completed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "Tất cả"
        case .upcoming: "Sắp tới"
        case .overdue: "Quá hạn"
        case .completed: "Hoàn thành"
        }
    }

    func includes(_ assignment: Assignment, now: Date) -> Bool {
        switch self {
        case .all: true
        case .upcoming: !assignment.isCompleted && !assignment.isOverdue(now: now)
        case .overdue: assignment.isOverdue(now: now)
        case .completed: assignment.isCompleted
        }
    }
}
