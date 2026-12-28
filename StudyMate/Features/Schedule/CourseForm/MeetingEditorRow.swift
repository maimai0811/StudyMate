import SwiftUI

struct MeetingEditorRow: View {
    @Binding var meeting: MeetingDraft
    var calendar: Calendar = .studyMate

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Text(meeting.weekday.shortName)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, Spacing.xs)
                    .padding(.vertical, 3)
                    .background(AppColor.background, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                Text(meeting.timeRangeText)
                    .foregroundStyle(meeting.isValid ? AppColor.textPrimary : AppColor.danger)
                Spacer()
            }

            Picker("Thứ", selection: $meeting.weekday) {
                ForEach(Weekday.mondayFirst) { weekday in
                    Text(weekday.fullName).tag(weekday)
                }
            }

            DatePicker("Bắt đầu", selection: startDate, displayedComponents: .hourAndMinute)
            DatePicker("Kết thúc", selection: endDate, displayedComponents: .hourAndMinute)

            if !meeting.isValid {
                Text("Giờ kết thúc phải sau giờ bắt đầu.")
                    .font(.footnote)
                    .foregroundStyle(AppColor.danger)
            }
        }
        .padding(.vertical, Spacing.xxs)
    }

    private var startDate: Binding<Date> {
        Binding(
            get: { meeting.start.date(on: .now, calendar: calendar) },
            set: { meeting.start = TimeOfDay(date: $0, calendar: calendar) }
        )
    }

    private var endDate: Binding<Date> {
        Binding(
            get: { meeting.end.date(on: .now, calendar: calendar) },
            set: { meeting.end = TimeOfDay(date: $0, calendar: calendar) }
        )
    }
}
