import SwiftUI

struct WeekStripView: View {
    let dates: [Date]
    let selectedDate: Date
    let calendar: Calendar
    let hasMeetings: (Date) -> Bool
    let onSelect: (Date) -> Void
    let onSwipe: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(dates, id: \.self) { date in
                dayButton(for: date)
            }
        }
        .padding(.vertical, Spacing.xs)
        .padding(.horizontal, Spacing.xxs)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { value in
                    if value.translation.width < -40 { onSwipe(1) }
                    if value.translation.width > 40 { onSwipe(-1) }
                }
        )
        .accessibilityElement(children: .contain)
    }

    private func dayButton(for date: Date) -> some View {
        let weekday = Weekday(date: date, calendar: calendar)
        let dayNumber = calendar.component(.day, from: date)
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let hasClass = hasMeetings(date)

        return Button {
            onSelect(date)
        } label: {
            VStack(spacing: Spacing.xxs) {
                Text(weekday.shortName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColor.textSecondary)
                Text("\(dayNumber)")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : AppColor.textPrimary)
                    .frame(width: 36, height: 36)
                    .background {
                        if isSelected {
                            Circle().fill(AppColor.primary)
                        }
                    }
                Circle()
                    .fill(dotColor(isSelected: isSelected, hasClass: hasClass))
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(weekday.fullName), ngày \(dayNumber)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(hasClass ? "Có lịch học" : "Không có lịch học")
    }

    private func dotColor(isSelected: Bool, hasClass: Bool) -> Color {
        guard hasClass else { return .clear }
        return isSelected ? AppColor.primary : Color.secondary.opacity(0.35)
    }
}
