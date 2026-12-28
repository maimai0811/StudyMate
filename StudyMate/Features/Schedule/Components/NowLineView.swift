import SwiftUI

struct NowLineView: View {
    let now: Date
    var calendar: Calendar = .studyMate

    var body: some View {
        HStack(spacing: Spacing.xs) {
            Text(TimeOfDay(date: now, calendar: calendar).formatted)
                .font(.caption.weight(.bold))
                .foregroundStyle(AppColor.danger)
                .frame(width: 44, alignment: .leading)
            Circle()
                .fill(AppColor.danger)
                .frame(width: 10, height: 10)
            Rectangle()
                .fill(AppColor.danger)
                .frame(height: 2)
        }
        .accessibilityLabel("Bây giờ, \(TimeOfDay(date: now, calendar: calendar).formatted)")
    }
}

#Preview {
    NowLineView(now: .now)
        .padding()
        .background(AppColor.background)
}
