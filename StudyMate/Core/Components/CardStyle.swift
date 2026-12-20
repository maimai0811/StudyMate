import SwiftUI

struct CardStyle: ViewModifier {
    var padding: CGFloat = Spacing.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
    }
}

extension View {
    /// Nền thẻ chuẩn của app: màu surface, bo góc 16pt.
    func cardStyle(padding: CGFloat = Spacing.md) -> some View {
        modifier(CardStyle(padding: padding))
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        Text("Nội dung thẻ").cardStyle()
        Text("Thẻ padding lớn").cardStyle(padding: Spacing.lg)
    }
    .padding()
    .background(AppColor.background)
}
