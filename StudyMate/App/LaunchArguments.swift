import Foundation

/// Tham số dòng lệnh khi chạy app, cấu hình trong Xcode: Edit Scheme → Run → Arguments.
enum LaunchArguments {
    /// Chèn dữ liệu mẫu nếu database trống, tiện cho demo và chụp màn hình.
    static let seedSampleData = "-seedSampleData"
    /// Dùng database trong bộ nhớ, mỗi lần chạy là dữ liệu mới (dùng cho UI test).
    static let inMemoryStore = "-inMemoryStore"

    static func contains(_ argument: String) -> Bool {
        ProcessInfo.processInfo.arguments.contains(argument)
    }
}
