import SwiftData
import SwiftUI

struct AssignmentsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Assignment.dueDate) private var assignments: [Assignment]
    @State private var viewModel = AssignmentsViewModel()

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { context in
                content(now: context.date)
            }
            .background(AppColor.background)
            .navigationTitle("Bài tập")
        }
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        if assignments.isEmpty {
            EmptyStateView(
                title: "Chưa có bài tập",
                systemImage: "checklist",
                message: "Thêm bài tập đầu tiên để theo dõi deadline."
            )
        } else {
            assignmentList(now: now)
        }
    }

    private func assignmentList(now: Date) -> some View {
        List {
            ForEach(viewModel.sections(from: assignments, now: now)) { section in
                Section {
                    ForEach(section.assignments) { assignment in
                        row(assignment, now: now)
                    }
                } header: {
                    Text(section.group.title)
                        .foregroundStyle(section.group == .overdue ? AppColor.danger : AppColor.textSecondary)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func row(_ assignment: Assignment, now: Date) -> some View {
        AssignmentRowView(
            assignment: assignment,
            dueText: viewModel.dueText(for: assignment, now: now),
            isOverdue: assignment.isOverdue(now: now),
            onToggle: { toggle(assignment) }
        )
        // Tắt vuốt hết cỡ để không xóa nhầm.
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Xóa", systemImage: "trash", role: .destructive) {
                withAnimation { modelContext.delete(assignment) }
            }
            Button(assignment.isCompleted ? "Chưa xong" : "Xong", systemImage: assignment.isCompleted ? "arrow.uturn.backward" : "checkmark") {
                toggle(assignment)
            }
            .tint(AppColor.success)
        }
    }

    private func toggle(_ assignment: Assignment) {
        withAnimation { assignment.setCompleted(!assignment.isCompleted) }
    }
}

#Preview("Có dữ liệu") {
    AssignmentsView()
        .modelContainer(PreviewData.container)
}

#Preview("Trống") {
    AssignmentsView()
        .modelContainer(PreviewData.emptyContainer)
}
