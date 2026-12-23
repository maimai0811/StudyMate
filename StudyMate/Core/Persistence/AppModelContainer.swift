import SwiftData

enum AppModelContainer {
    static let schema = Schema([
        Course.self,
        ClassMeeting.self,
        Assignment.self,
        FocusSession.self,
    ])

    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
