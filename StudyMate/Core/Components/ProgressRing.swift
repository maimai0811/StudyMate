import SwiftUI

/// Vòng tiến độ tròn, dùng cho mục tiêu học trong ngày và đồng hồ Pomodoro.
struct ProgressRing<Label: View>: View {
    /// Giá trị từ 0 đến 1.
    let progress: Double
    var color: Color = AppColor.primary
    var lineWidth: CGFloat = 12
    @ViewBuilder var label: () -> Label

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)
            label()
        }
    }
}

#Preview {
    ProgressRing(progress: 0.65) {
        Text("65%").font(.title.bold())
    }
    .frame(width: 160, height: 160)
}
