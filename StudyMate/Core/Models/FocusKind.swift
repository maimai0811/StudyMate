import Foundation

enum FocusKind: String, CaseIterable, Identifiable, Codable {
    case focus, shortBreak, longBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus: "Tập trung"
        case .shortBreak: "Nghỉ ngắn"
        case .longBreak: "Nghỉ dài"
        }
    }
}
