import SwiftData
import SwiftUI

struct DayTimelineView: View {
    let meetings: [ClassMeeting]
    let date: Date
    let now: Date
    let viewModel: ScheduleViewModel
    var onSelect: ((ClassMeeting) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(Array(meetings.enumerated()), id: \.element.persistentModelID) { index, meeting in
                if viewModel.nowLineIndex(in: meetings, on: date, now: now) == index {
                    NowLineView(now: now, calendar: viewModel.calendar)
                }
                meetingRow(meeting)
            }
            if viewModel.nowLineIndex(in: meetings, on: date, now: now) == meetings.count {
                NowLineView(now: now, calendar: viewModel.calendar)
            }
        }
    }

    private func meetingRow(_ meeting: ClassMeeting) -> some View {
        let status = viewModel.status(of: meeting, on: date, now: now)
        let highlighted = viewModel.highlightedMeeting(on: date, from: meetings, now: now)
        let badge: String? = {
            guard highlighted?.persistentModelID == meeting.persistentModelID else { return nil }
            return status == .ongoing ? "Đang diễn ra" : "Tiếp theo"
        }()

        return HStack(alignment: .top, spacing: Spacing.xs) {
            Text(meeting.startTime.formatted)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColor.textSecondary)
                .frame(width: 44, alignment: .leading)
                .padding(.top, Spacing.sm)
            ClassCardView(meeting: meeting, status: status, badge: badge)
        }
        .contentShape(Rectangle())
        .onTapGesture { onSelect?(meeting) }
    }
}
