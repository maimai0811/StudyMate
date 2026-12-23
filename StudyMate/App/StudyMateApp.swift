import SwiftData
import SwiftUI

@main
struct StudyMateApp: App {
    private let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try AppModelContainer.make(inMemory: LaunchArguments.contains(LaunchArguments.inMemoryStore))
        } catch {
            fatalError("Không khởi tạo được cơ sở dữ liệu: \(error)")
        }

        if LaunchArguments.contains(LaunchArguments.seedSampleData) {
            SampleData.insertIfEmpty(into: modelContainer.mainContext)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(modelContainer)
    }
}
