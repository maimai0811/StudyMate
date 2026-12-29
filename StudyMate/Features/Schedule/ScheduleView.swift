import SwiftData
import SwiftUI

struct ScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ClassMeeting.startMinute) private var meetings: [ClassMeeting]
    @Query private var courses: [Course]
    @State private var viewModel = ScheduleViewModel()

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { context in
                content(now: context.date)
            }
            .background(AppColor.background)
            .navigationTitle("Lịch học")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Thêm môn học", systemImage: "plus") {
                        viewModel.isPresentingNewCourse = true
                    }
                }
            }
            .sheet(isPresented: $viewModel.isPresentingNewCourse) {
                CourseFormView()
            }
            .sheet(item: $viewModel.courseToEdit) { course in
                CourseFormView(course: course)
            }
            .confirmationDialog(
                "Xóa môn học?",
                isPresented: Binding(
                    get: { viewModel.courseToDelete != nil },
                    set: { if !$0 { viewModel.courseToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Xóa", role: .destructive) {
                    if let course = viewModel.courseToDelete {
                        modelContext.delete(course)
                        modelContext.saveChanges()
                    }
                    viewModel.courseToDelete = nil
                }
                Button("Hủy", role: .cancel) {
                    viewModel.courseToDelete = nil
                }
            } message: {
                Text("Các buổi học của môn sẽ bị xóa. Bài tập và phiên học vẫn được giữ lại.")
            }
        }
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        if courses.isEmpty {
            EmptyStateView(
                title: "Chưa có môn học",
                systemImage: "calendar.badge.plus",
                message: "Thêm môn học đầu tiên để xem thời khóa biểu.",
                actionTitle: "Thêm môn học",
                action: { viewModel.isPresentingNewCourse = true }
            )
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Picker("Chế độ xem", selection: $viewModel.mode) {
                        ForEach(ScheduleMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if viewModel.mode == .day {
                        WeekStripView(
                            dates: viewModel.weekDates,
                            selectedDate: viewModel.selectedDate,
                            calendar: viewModel.calendar,
                            hasMeetings: { viewModel.hasMeetings(on: $0, from: meetings) },
                            onSelect: viewModel.select,
                            onSwipe: { weeks in
                                if weeks > 0 { viewModel.goToNextWeek() } else { viewModel.goToPreviousWeek() }
                            }
                        )

                        let dayMeetings = viewModel.meetings(on: viewModel.selectedDate, from: meetings)
                        if dayMeetings.isEmpty {
                            EmptyStateView(
                                title: "Không có lịch học",
                                systemImage: "cup.and.saucer",
                                message: "Ngày này không có buổi học nào."
                            )
                            .frame(minHeight: 280)
                        } else {
                            DayTimelineView(
                                meetings: dayMeetings,
                                date: viewModel.selectedDate,
                                now: now,
                                viewModel: viewModel,
                                onEdit: { viewModel.courseToEdit = $0 },
                                onDelete: { viewModel.courseToDelete = $0 }
                            )
                        }
                    } else {
                        WeekGridView(
                            dates: viewModel.weekDates,
                            meetings: meetings,
                            viewModel: viewModel,
                            now: now,
                            onSelectDay: { date in
                                viewModel.select(date)
                                viewModel.mode = .day
                            },
                            onEdit: { viewModel.courseToEdit = $0 },
                            onDelete: { viewModel.courseToDelete = $0 }
                        )
                    }
                }
                .padding(Spacing.md)
            }
        }
    }
}

#Preview("Có dữ liệu") {
    ScheduleView()
        .modelContainer(PreviewData.container)
}

#Preview("Trống") {
    ScheduleView()
        .modelContainer(PreviewData.emptyContainer)
}
