import SwiftUI

/// Bảng màu ngữ nghĩa của app. View chỉ dùng các màu ở đây, không hard-code mã màu.
enum AppColor {
    static let primary = Color.accentColor
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let surfaceElevated = Color(uiColor: .tertiarySystemGroupedBackground)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let separator = Color(uiColor: .separator)

    static let success = Color.green
    static let warning = Color.orange
    static let danger = Color.red

    static let focus = Color.accentColor
    static let shortBreak = Color.teal
    static let longBreak = Color.green
}

/// Màu gán cho từng môn học. Lưu `hex` vào database để dữ liệu không phụ thuộc vào code.
enum CourseColor: String, CaseIterable, Identifiable {
    case indigo, blue, teal, green, orange, red, pink, purple

    var id: String { rawValue }

    var hex: String {
        switch self {
        case .indigo: "#5856D6"
        case .blue: "#007AFF"
        case .teal: "#30B0C7"
        case .green: "#34C759"
        case .orange: "#FF9500"
        case .red: "#FF3B30"
        case .pink: "#FF2D55"
        case .purple: "#AF52DE"
        }
    }

    var color: Color { Color(hex: hex) ?? .accentColor }
}
