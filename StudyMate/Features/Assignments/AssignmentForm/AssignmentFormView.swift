import SwiftData
import SwiftUI

struct AssignmentFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Course.name) private var courses: [Course]
    @State private var viewModel: AssignmentFormViewModel

    init(assignment: Assignment? = nil) {
        _viewModel = State(initialValue: AssignmentFormViewModel(assignment: assignment))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Tiêu đề", text: $viewModel.title)
                        .font(.body.weight(.semibold))
                    TextField("Ghi chú (tùy chọn)", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Chi tiết") {
                    coursePicker
                    // Tách ngày và giờ: ngày tiếng Việt dài, để chung một hàng sẽ bị xuống dòng.
                    DatePicker(selection: $viewModel.dueDate, displayedComponents: .date) {
                        Label("Hạn nộp", systemImage: "calendar")
                    }
                    DatePicker(selection: $viewModel.dueDate, displayedComponents: .hourAndMinute) {
                        Label("Giờ nộp", systemImage: "clock")
                    }
                }

                Section("Mức ưu tiên") {
                    Picker("Mức ưu tiên", selection: $viewModel.priority) {
                        ForEach(Priority.allCases) { priority in
                            Text(priority.title).tag(priority)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Nhắc nhở") {
                    Toggle(isOn: $viewModel.hasReminder) {
                        Label("Nhắc trước hạn", systemImage: "bell")
                    }
                    if viewModel.hasReminder {
                        Picker("Thời gian nhắc", selection: $viewModel.reminderMinutes) {
                            ForEach(AssignmentFormViewModel.reminderOptions, id: \.self) { minutes in
                                Text(AssignmentFormViewModel.reminderTitle(minutes: minutes)).tag(minutes)
                            }
                        }
                    }
                }
            }
            .environment(\.locale, Locale(identifier: "vi_VN"))
            .navigationTitle(viewModel.isEditing ? "Sửa bài tập" : "Bài tập mới")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        viewModel.save(into: modelContext)
                        dismiss()
                    }
                    .disabled(!viewModel.canSave)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    /// Dùng `Menu` thay vì `Picker` trần để hiện được chấm màu của môn đang chọn.
    private var coursePicker: some View {
        LabeledContent {
            Menu {
                Picker("Môn học", selection: $viewModel.course) {
                    Text("Không có").tag(Course?.none)
                    ForEach(courses) { course in
                        Text(course.name).tag(Course?.some(course))
                    }
                }
            } label: {
                HStack(spacing: Spacing.xs) {
                    if let course = viewModel.course {
                        Circle()
                            .fill(course.color)
                            .frame(width: 10, height: 10)
                    }
                    Text(viewModel.course?.name ?? "Không có")
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                }
                .foregroundStyle(AppColor.textSecondary)
            }
            .accessibilityLabel("Môn học, \(viewModel.course?.name ?? "không có")")
        } label: {
            Label("Môn học", systemImage: "book.closed")
        }
    }
}

#Preview("Thêm mới") {
    AssignmentFormView()
        .modelContainer(PreviewData.container)
}

#Preview("Sửa") {
    AssignmentFormView(assignment: PreviewData.assignment)
        .modelContainer(PreviewData.container)
}
