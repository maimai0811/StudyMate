import SwiftUI

/// Màn hình trạng thái rỗng, dùng khi chưa có dữ liệu.
/// Bọc `ContentUnavailableView` để giữ giao diện đồng nhất giữa các tính năng.
struct EmptyStateView: View {
    let title: LocalizedStringKey
    let systemImage: String
    let message: LocalizedStringKey
    var actionTitle: LocalizedStringKey?
    var action: (() -> Void)?

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(message)
        } actions: {
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
    }
}

#Preview {
    EmptyStateView(
        title: "Chưa có môn học",
        systemImage: "calendar.badge.plus",
        message: "Thêm môn học đầu tiên để xem thời khóa biểu.",
        actionTitle: "Thêm môn học",
        action: {}
    )
}
