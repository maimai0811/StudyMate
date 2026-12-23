import Foundation
import SwiftData

/// Một phiên Pomodoro đã hoàn thành.
@Model
final class FocusSession {
    var startedAt: Date = Date()
    var durationSeconds: Int = 0
    var kindRaw: String = "focus"
    var course: Course?

    init(startedAt: Date, durationSeconds: Int, kind: FocusKind = .focus, course: Course? = nil) {
        self.startedAt = startedAt
        self.durationSeconds = durationSeconds
        self.kindRaw = kind.rawValue
        self.course = course
    }

    var kind: FocusKind {
        get { FocusKind(rawValue: kindRaw) ?? .focus }
        set { kindRaw = newValue.rawValue }
    }

    var endedAt: Date { startedAt.addingTimeInterval(TimeInterval(durationSeconds)) }
}
