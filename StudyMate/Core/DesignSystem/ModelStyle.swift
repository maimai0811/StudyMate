import SwiftUI

extension Course {
    var color: Color { Color(hex: colorHex) ?? AppColor.primary }
}

extension Priority {
    var color: Color {
        switch self {
        case .low: AppColor.success
        case .medium: AppColor.warning
        case .high: AppColor.danger
        }
    }
}

extension FocusKind {
    var color: Color {
        switch self {
        case .focus: AppColor.focus
        case .shortBreak: AppColor.shortBreak
        case .longBreak: AppColor.longBreak
        }
    }
}
