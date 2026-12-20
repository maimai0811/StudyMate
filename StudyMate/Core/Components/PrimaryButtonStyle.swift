import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = AppColor.primary
    var isFullWidth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(color, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        Button("Bắt đầu") {}
            .buttonStyle(PrimaryButtonStyle())
        Button("Lưu") {}
            .buttonStyle(PrimaryButtonStyle(isFullWidth: true))
    }
    .padding()
}
