import SwiftUI

struct AssignmentFilterBar: View {
    @Binding var selection: AssignmentFilter
    let overdueCount: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.xs) {
                ForEach(AssignmentFilter.allCases) { filter in
                    chip(for: filter)
                }
            }
        }
    }

    private func chip(for filter: AssignmentFilter) -> some View {
        let isSelected = selection == filter
        let badgeCount = filter == .overdue ? overdueCount : 0

        return Button {
            withAnimation { selection = filter }
        } label: {
            HStack(spacing: Spacing.xxs) {
                Text(filter.title)
                    .font(.subheadline.weight(.medium))
                if badgeCount > 0 {
                    Text("\(badgeCount)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(AppColor.danger, in: Capsule())
                }
            }
            .foregroundStyle(isSelected ? .white : AppColor.textPrimary)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(isSelected ? AppColor.primary : AppColor.surface, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badgeCount > 0 ? "\(filter.title), \(badgeCount) bài" : filter.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var filter = AssignmentFilter.all
    AssignmentFilterBar(selection: $filter, overdueCount: 1)
        .padding()
        .background(AppColor.background)
}
