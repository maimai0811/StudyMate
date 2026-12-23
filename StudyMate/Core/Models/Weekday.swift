import Foundation

/// Thứ trong tuần. Raw value trùng với `Calendar.component(.weekday)`: 1 = Chủ nhật, 2 = Thứ 2...
/// Nhờ vậy cách gọi “Thứ N” của tiếng Việt khớp luôn với raw value.
enum Weekday: Int, CaseIterable, Identifiable, Codable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    /// Thứ tự hiển thị trong app: tuần bắt đầu từ Thứ 2.
    static let mondayFirst: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]

    var id: Int { rawValue }

    init(date: Date, calendar: Calendar = .current) {
        self = Weekday(rawValue: calendar.component(.weekday, from: date)) ?? .monday
    }

    /// Vị trí trong tuần bắt đầu từ Thứ 2 (Thứ 2 = 0, Chủ nhật = 6), dùng để sắp xếp.
    var mondayFirstIndex: Int { (rawValue + 5) % 7 }

    var shortName: String {
        self == .sunday ? "CN" : "T\(rawValue)"
    }

    var fullName: String {
        self == .sunday ? "Chủ nhật" : "Thứ \(rawValue)"
    }
}
