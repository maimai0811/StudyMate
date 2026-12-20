import SwiftUI

struct TodayView: View {
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            EmptyStateView(
                title: "Tổng quan hôm nay",
                systemImage: "house",
                message: "Môn học tiếp theo, deadline gần nhất và tiến độ học trong ngày sẽ hiển thị ở đây (Bước 6)."
            )
            .background(AppColor.background)
            .navigationTitle("Hôm nay")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cài đặt", systemImage: "gearshape") {
                        isShowingSettings = true
                    }
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
            }
        }
    }
}

#Preview {
    TodayView()
}
