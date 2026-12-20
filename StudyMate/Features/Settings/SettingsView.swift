import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            EmptyStateView(
                title: "Cài đặt",
                systemImage: "gearshape",
                message: "Thời lượng Pomodoro, thông báo, giao diện và ngôn ngữ sẽ được xây dựng ở Bước 9."
            )
            .background(AppColor.background)
            .navigationTitle("Cài đặt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
