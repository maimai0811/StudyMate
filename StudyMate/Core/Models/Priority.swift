import Foundation

enum Priority: Int, CaseIterable, Identifiable, Codable, Comparable {
    case low = 0, medium, high

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .low: "Thấp"
        case .medium: "Trung bình"
        case .high: "Cao"
        }
    }

    static func < (lhs: Priority, rhs: Priority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
