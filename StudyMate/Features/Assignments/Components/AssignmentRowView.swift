import SwiftData
import SwiftUI

struct AssignmentRowView: View {
    let assignment: Assignment
    let dueText: String
    let isOverdue: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Button(action: onToggle) {
                Image(systemName: assignment.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(assignment.isCompleted ? AppColor.primary : assignment.priority.color)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(assignment.isCompleted ? "Bỏ đánh dấu hoàn thành" : "Đánh dấu hoàn thành")

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(assignment.title)
                    .font(.body.weight(.medium))
                    .strikethrough(assignment.isCompleted)
                    .foregroundStyle(assignment.isCompleted ? AppColor.textSecondary : AppColor.textPrimary)

                HStack(spacing: Spacing.xs) {
                    if let course = assignment.course {
                        TagChip(text: course.name, color: course.color)
                            .lineLimit(1)
                            .opacity(assignment.isCompleted ? 0.5 : 1)
                    }
                    Text(dueText)
                        .font(.footnote.weight(isOverdue ? .semibold : .regular))
                        .foregroundStyle(isOverdue ? AppColor.danger : AppColor.textSecondary)
                        .fixedSize()
                }
            }

            Spacer(minLength: 0)

            if !assignment.isCompleted, assignment.priority > .low {
                Image(systemName: "flag.fill")
                    .font(.footnote)
                    .foregroundStyle(assignment.priority.color)
                    .accessibilityLabel("Ưu tiên \(assignment.priority.title)")
            }
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    List {
        AssignmentRowView(assignment: PreviewData.assignment, dueText: "Hôm qua, 23:59", isOverdue: true, onToggle: {})
    }
    .modelContainer(PreviewData.container)
}
