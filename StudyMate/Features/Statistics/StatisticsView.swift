import SwiftUI

struct StatisticsView: View {
    var body: some View {
        NavigationStack {
            EmptyStateView(
                title: "Chưa có dữ liệu",
                systemImage: "chart.bar",
                message: "Biểu đồ thời gian học theo ngày và theo môn sẽ được xây dựng ở Bước 7."
            )
            .background(AppColor.background)
            .navigationTitle("Thống kê")
        }
    }
}

#Preview {
    StatisticsView()
}
