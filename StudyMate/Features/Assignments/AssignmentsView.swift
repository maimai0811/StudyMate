import SwiftUI

struct AssignmentsView: View {
    var body: some View {
        NavigationStack {
            EmptyStateView(
                title: "Chưa có bài tập",
                systemImage: "checklist",
                message: "Danh sách deadline, bộ lọc và tìm kiếm sẽ được xây dựng ở Bước 3."
            )
            .background(AppColor.background)
            .navigationTitle("Bài tập")
        }
    }
}

#Preview {
    AssignmentsView()
}
