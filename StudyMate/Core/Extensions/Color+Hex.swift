import SwiftUI

extension Color {
    /// Tạo màu từ chuỗi hex dạng `#RRGGBB` hoặc `RRGGBB`. Trả về `nil` nếu chuỗi không hợp lệ.
    init?(hex: String) {
        guard let rgb = Color.rgbComponents(fromHex: hex) else { return nil }
        self.init(red: rgb.red, green: rgb.green, blue: rgb.blue)
    }

    static func rgbComponents(fromHex hex: String) -> (red: Double, green: Double, blue: Double)? {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        guard value.count == 6, let number = UInt32(value, radix: 16) else { return nil }

        return (
            red: Double((number >> 16) & 0xFF) / 255,
            green: Double((number >> 8) & 0xFF) / 255,
            blue: Double(number & 0xFF) / 255
        )
    }
}
