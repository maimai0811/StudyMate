import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case today, schedule, assignments, focus, statistics

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .today: "Hôm nay"
        case .schedule: "Lịch học"
        case .assignments: "Bài tập"
        case .focus: "Tập trung"
        case .statistics: "Thống kê"
        }
    }

    var systemImage: String {
        switch self {
        case .today: "house.fill"
        case .schedule: "calendar"
        case .assignments: "checklist"
        case .focus: "timer"
        case .statistics: "chart.bar.fill"
        }
    }
}
