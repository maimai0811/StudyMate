import SwiftUI

struct FocusView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.xl) {
                ProgressRing(progress: 0, lineWidth: 16) {
                    VStack(spacing: Spacing.xxs) {
                        Text("25:00")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("Tập trung")
                            .font(.subheadline)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
                .frame(width: 260, height: 260)

                Text("Đồng hồ Pomodoro sẽ được xây dựng ở Bước 5.")
                    .font(.footnote)
                    .foregroundStyle(AppColor.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColor.background)
            .navigationTitle("Tập trung")
        }
    }
}

#Preview {
    FocusView()
}
