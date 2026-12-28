import SwiftData
import SwiftUI

struct CourseFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: CourseFormViewModel

    init(course: Course? = nil) {
        _viewModel = State(initialValue: CourseFormViewModel(course: course))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin") {
                    TextField("Tên môn học", text: $viewModel.name)
                    TextField("Mã môn", text: $viewModel.code)
                    TextField("Giảng viên", text: $viewModel.teacher)
                    TextField("Phòng học", text: $viewModel.room)
                }

                Section("Màu sắc") {
                    CourseColorPicker(colorHex: $viewModel.colorHex)
                }

                Section("Buổi học trong tuần") {
                    ForEach($viewModel.meetings) { $meeting in
                        MeetingEditorRow(meeting: $meeting)
                    }
                    .onDelete { offsets in
                        viewModel.meetings.remove(atOffsets: offsets)
                    }

                    Button("Thêm buổi học", systemImage: "plus") {
                        viewModel.addMeeting()
                    }
                }

                Section("Nhắc nhở") {
                    Toggle("Nhắc trước giờ học", isOn: $viewModel.remindBeforeClass)
                    if viewModel.remindBeforeClass {
                        Picker("Thời gian nhắc", selection: $viewModel.reminderMinutes) {
                            ForEach(CourseFormViewModel.reminderOptions, id: \.self) { minutes in
                                Text("\(minutes) phút trước").tag(minutes)
                            }
                        }
                    }
                }

                if let message = viewModel.validationMessage, !viewModel.trimmedName.isEmpty || viewModel.isEditing {
                    Section {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(AppColor.danger)
                    }
                }
            }
            .navigationTitle(viewModel.isEditing ? "Sửa môn học" : "Môn học mới")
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
}

#Preview("Thêm mới") {
    CourseFormView()
        .modelContainer(PreviewData.emptyContainer)
}

#Preview("Sửa") {
    CourseFormView(course: PreviewData.course)
        .modelContainer(PreviewData.container)
}
