import SwiftUI

struct ClassCardView: View {
    let meeting: ClassMeeting
    var status: MeetingStatus = .upcoming
    var badge: String?

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(courseColor)
                .frame(width: 5)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(courseName)
                        .font(.headline)
                    Spacer(minLength: Spacing.xs)
                    if let badge {
                        Text(badge)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColor.primary)
                            .padding(.horizontal, Spacing.xs)
                            .padding(.vertical, 3)
                            .background(AppColor.primary.opacity(0.15), in: Capsule())
                    }
                }
                Text(metaLine)
                    .font(.subheadline)
                    .foregroundStyle(AppColor.textSecondary)
                if let teacher = meeting.course?.teacher, !teacher.isEmpty {
                    Text(teacher)
                        .font(.subheadline)
                        .foregroundStyle(AppColor.textSecondary)
                }
            }
        }
        .padding(Spacing.sm)
        .background {
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .fill(AppColor.surface)
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [courseColor.opacity(0.12), .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
        }
        .opacity(status == .past ? 0.5 : 1)
        .accessibilityElement(children: .combine)
    }

    private var courseColor: Color { meeting.course?.color ?? AppColor.primary }
    private var courseName: String { meeting.course?.name ?? "Môn học" }

    private var metaLine: String {
        let room = meeting.course?.room ?? ""
        return room.isEmpty ? meeting.timeRangeText : "\(meeting.timeRangeText) · \(room)"
    }
}
