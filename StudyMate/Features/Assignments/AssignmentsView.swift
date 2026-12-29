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
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Thêm bài tập", systemImage: "plus") {
                        viewModel.isPresentingNewAssignment = true
                    }
                }
            }
            .sheet(isPresented: $viewModel.isPresentingNewAssignment) {
                AssignmentFormView()
            }
            .sheet(item: $viewModel.assignmentToEdit) { assignment in
                AssignmentFormView(assignment: assignment)
            }
        }
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        if assignments.isEmpty {
            EmptyStateView(
                title: "Chưa có bài tập",
                systemImage: "checklist",
                message: "Thêm bài tập đầu tiên để theo dõi deadline.",
                actionTitle: "Thêm bài tập",
                action: { viewModel.isPresentingNewAssignment = true }
            )
        } else {
            assignmentList(now: now)
        }
    }

    private func assignmentList(now: Date) -> some View {
        let sections = viewModel.visibleSections(from: assignments, now: now)

        return List {
            Section {
                AssignmentFilterBar(
                    selection: $viewModel.filter,
                    overdueCount: viewModel.overdueCount(in: assignments, now: now)
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if sections.isEmpty {
                EmptyStateView(
                    title: "Không có bài tập nào",
                    systemImage: "magnifyingglass",
                    message: "Thử đổi bộ lọc hoặc từ khóa tìm kiếm."
                )
                .listRowBackground(Color.clear)
            }

            ForEach(sections) { section in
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
        .listSectionSpacing(.compact)
        .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Tìm bài tập")
    }

    private func row(_ assignment: Assignment, now: Date) -> some View {
        AssignmentRowView(
            assignment: assignment,
            dueText: viewModel.dueText(for: assignment, now: now),
            isOverdue: assignment.isOverdue(now: now),
            onToggle: { toggle(assignment) }
        )
        .onTapGesture { viewModel.assignmentToEdit = assignment }
        .accessibilityAction(named: "Sửa bài tập") { viewModel.assignmentToEdit = assignment }
        // Tắt vuốt hết cỡ để không xóa nhầm.
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Xóa", systemImage: "trash", role: .destructive) {
                withAnimation { modelContext.delete(assignment) }
                modelContext.saveChanges()
            }
            Button(assignment.isCompleted ? "Chưa xong" : "Xong", systemImage: assignment.isCompleted ? "arrow.uturn.backward" : "checkmark") {
                toggle(assignment)
            }
            .tint(AppColor.success)
        }
    }

    private func toggle(_ assignment: Assignment) {
        withAnimation { assignment.setCompleted(!assignment.isCompleted) }
        modelContext.saveChanges()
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
