import SwiftUI

/// Nhãn nhỏ có màu, dùng cho tên môn học, mức ưu tiên...
struct TagChip: View {
    let text: String
    var color: Color = AppColor.primary
    var systemImage: String?

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(color)
        .padding(.horizontal, Spacing.xs)
        .padding(.vertical, Spacing.xxs)
        .background(color.opacity(0.15), in: Capsule())
    }
}

#Preview {
    HStack {
        TagChip(text: "Cấu trúc dữ liệu", color: CourseColor.indigo.color)
        TagChip(text: "Cao", color: AppColor.danger, systemImage: "flag.fill")
    }
}
