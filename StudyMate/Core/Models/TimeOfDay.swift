import Foundation

/// Giờ trong ngày, không gắn với ngày cụ thể. Lưu xuống database dưới dạng số phút từ 0h.
struct TimeOfDay: Hashable, Comparable, Codable {
    static let minutesPerDay = 24 * 60

    let totalMinutes: Int

    init(totalMinutes: Int) {
        self.totalMinutes = min(max(totalMinutes, 0), Self.minutesPerDay - 1)
    }

    init(hour: Int, minute: Int = 0) {
        self.init(totalMinutes: hour * 60 + minute)
    }

    init(date: Date, calendar: Calendar = .current) {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        self.init(hour: components.hour ?? 0, minute: components.minute ?? 0)
    }

    var hour: Int { totalMinutes / 60 }
    var minute: Int { totalMinutes % 60 }

    /// Dạng `HH:mm`, ví dụ `09:30`.
    var formatted: String { String(format: "%02d:%02d", hour, minute) }

    func date(on day: Date, calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        lhs.totalMinutes < rhs.totalMinutes
    }
}
