import Foundation

enum ScheduleMode: String, CaseIterable, Identifiable {
    case day, week

    var id: String { rawValue }

    var title: String {
        switch self {
        case .day: "Ngày"
        case .week: "Tuần"
        }
    }
}

enum MeetingStatus: Equatable {
    case past, ongoing, upcoming
}
