import Foundation

/// Nhóm bài tập theo hạn nộp. Thứ tự khai báo cũng là thứ tự hiển thị.
enum AssignmentGroup: Int, CaseIterable, Identifiable {
    case overdue, today, tomorrow, thisWeek, later, completed

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .overdue: "Quá hạn"
        case .today: "Hôm nay"
        case .tomorrow: "Ngày mai"
        case .thisWeek: "Tuần này"
        case .later: "Sau đó"
        case .completed: "Đã hoàn thành"
        }
    }
}

struct AssignmentSection: Identifiable {
    let group: AssignmentGroup
    let assignments: [Assignment]

    var id: AssignmentGroup { group }
}
