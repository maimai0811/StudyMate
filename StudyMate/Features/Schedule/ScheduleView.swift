import SwiftUI

struct ScheduleView: View {
    var body: some View {
        NavigationStack {
            EmptyStateView(
                title: "Chưa có môn học",
                systemImage: "calendar.badge.plus",
                message: "Thời khóa biểu theo ngày và theo tuần sẽ được xây dựng ở Bước 2."
            )
            .background(AppColor.background)
            .navigationTitle("Lịch học")
        }
    }
}

#Preview {
    ScheduleView()
}
