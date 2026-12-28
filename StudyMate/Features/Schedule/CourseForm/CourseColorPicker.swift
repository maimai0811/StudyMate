import SwiftUI

struct CourseColorPicker: View {
    @Binding var colorHex: String

    var body: some View {
        HStack {
            ForEach(CourseColor.allCases) { courseColor in
                Button {
                    colorHex = courseColor.hex
                } label: {
                    Circle()
                        .fill(courseColor.color)
                        .frame(width: 30, height: 30)
                        .overlay {
                            if colorHex.caseInsensitiveCompare(courseColor.hex) == .orderedSame {
                                Circle()
                                    .stroke(AppColor.surface, lineWidth: 3)
                                    .padding(-3)
                                Circle()
                                    .stroke(courseColor.color, lineWidth: 2)
                                    .padding(-6)
                            }
                        }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("Màu \(courseColor.rawValue)")
                .accessibilityAddTraits(colorHex.caseInsensitiveCompare(courseColor.hex) == .orderedSame ? .isSelected : [])
            }
        }
        .padding(.vertical, Spacing.xs)
    }
}

#Preview {
    @Previewable @State var hex = CourseColor.blue.hex
    CourseColorPicker(colorHex: $hex)
        .padding()
}
