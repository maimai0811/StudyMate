import SwiftData
import SwiftUI

struct WeekGridView: View {
    let dates: [Date]
    let meetings: [ClassMeeting]
    let viewModel: ScheduleViewModel
    let now: Date
    var onSelectDay: (Date) -> Void
    var onEdit: ((Course) -> Void)?
    var onDelete: ((Course) -> Void)?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: Spacing.xs) {
                ForEach(dates, id: \.self) { date in
                    dayColumn(for: date)
                }
            }
        }
    }

    private func dayColumn(for date: Date) -> some View {
        let weekday = Weekday(date: date, calendar: viewModel.calendar)
        let dayMeetings = viewModel.meetings(on: date, from: meetings)
        let isSelected = viewModel.isSelected(date)

        return VStack(alignment: .leading, spacing: Spacing.xs) {
            Button {
                onSelectDay(date)
            } label: {
                VStack(spacing: 2) {
                    Text(weekday.shortName)
                        .font(.caption.weight(.semibold))
                    Text("\(viewModel.calendar.component(.day, from: date))")
                        .font(.headline)
                }
                .foregroundStyle(isSelected ? .white : AppColor.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.xs)
                .background(isSelected ? AppColor.primary : AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
            }
            .buttonStyle(.plain)

            if dayMeetings.isEmpty {
                Text("Trống")
                    .font(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: 64)
            } else {
                ForEach(dayMeetings, id: \.persistentModelID) { meeting in
                    weekChip(meeting, date: date)
                }
            }
        }
        .frame(width: 108)
    }

    private func weekChip(_ meeting: ClassMeeting, date: Date) -> some View {
        let status = viewModel.status(of: meeting, on: date, now: now)
        return VStack(alignment: .leading, spacing: 2) {
            Text(meeting.startTime.formatted)
                .font(.caption2.weight(.semibold))
            Text(meeting.course?.name ?? "Môn học")
                .font(.caption.weight(.medium))
                .lineLimit(2)
        }
        .padding(Spacing.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(AppColor.textPrimary)
        .background((meeting.course?.color ?? AppColor.primary).opacity(0.18), in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
        .overlay(alignment: .leading) {
            Capsule()
                .fill(meeting.course?.color ?? AppColor.primary)
                .frame(width: 3)
                .padding(.vertical, 6)
        }
        .opacity(status == .past ? 0.5 : 1)
        .contextMenu {
            if let course = meeting.course {
                Button("Sửa môn học", systemImage: "pencil") { onEdit?(course) }
                Button("Xóa môn học", systemImage: "trash", role: .destructive) { onDelete?(course) }
            }
        }
    }
}
